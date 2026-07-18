#!/usr/bin/env python3
"""
Seleção / atrito amostral (resposta ao ponto O4 da revisão).

A amostra de análise contém apenas quem completou todas as provas (~46% dos
inscritos foram dropados no filtro de presença do SQL). Como completar é
pós-tratamento e correlacionado com renda/desempenho, condicionar nele induz
viés de seleção. Este script:

  1. Lê o raw via DuckDB SEM o filtro de presença (todos os inscritos das 5
     cidades), reconstruindo as features exatamente como o pipeline principal.
  2. Diagnostica a taxa de completude por cidade × faixa de renda.
  3. Ajusta um modelo logístico de completude e grava pesos IPW estabilizados
     (1/P̂ normalizados) nos CSVs de análise por cidade.

Os mapas de renda/educação/cor-raça replicam os de
`src/utils/preprocessing.adicionar_variaveis_socioeconomicas` e do SQL
`enem_2023_create_filtered_table.sql` — mantê-los em sincronia se aqueles mudarem.

Uso:
    python selection_weights.py
    python selection_weights.py --raw-path /caminho/MICRODADOS_ENEM_2023.csv
"""

import argparse
from pathlib import Path

import duckdb
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.linear_model import LogisticRegression

ROOT = Path(__file__).resolve().parent.parent.parent
PSM_DIR = ROOT / "scripts" / "psm_causal_analysis"
OUTPUT_DIR = PSM_DIR / "robustness_outputs"

# nome da cidade (municipio_prova no raw) -> slug das pastas/CSVs
CIDADES = {
    "Caruaru": "caruaru",
    "Imperatriz": "imperatriz",
    "Jundiaí": "jundiai",
    "Londrina": "londrina",
    "Sobral": "sobral",
}

# Q006 (letra) -> renda mensal familiar (ponto médio em reais).
# Composição: SQL letra->faixa textual + preprocessing faixa->reais.
RENDA_MAP = {
    "A": 0, "B": 1320, "C": 1650, "D": 2274, "E": 2974, "F": 3630, "G": 4620,
    "H": 5940, "I": 7260, "J": 8580, "K": 9900, "L": 11220, "M": 12540,
    "N": 14520, "O": 17820, "P": 23100, "Q": 26400,
}

# Q001/Q002 (letra) -> nível educacional 0-5 (B e C ambos = Fundamental incompleto).
EDUC_MAP = {"A": 0, "B": 1, "C": 1, "D": 2, "E": 3, "F": 4, "G": 5, "H": 0}

# TP_COR_RACA (código) -> categoria textual (referência = branca).
COR_RACA_MAP = {
    0: "nao_informado", 1: "branca", 2: "preta", 3: "parda",
    4: "amarela", 5: "indigena", 6: "nao_dispoe_informacao",
}

# Covariáveis de registo (pré-exame) do modelo de completude.
COR_DUMMIES = ["cor_raca_amarela", "cor_raca_indigena", "cor_raca_nao_informado",
               "cor_raca_parda", "cor_raca_preta"]
BASE_FEATURES = ["renda_per_capita", "nivel_educacional_pais", "faixa_etaria",
                 "qtd_pessoas_moram_residencia", "sexo_M"] + COR_DUMMIES


def carregar_inscritos(raw_path):
    """Todos os inscritos das 5 cidades (sem filtro de presença) via DuckDB."""
    lista = "', '".join(CIDADES.keys())
    q = f"""
        SELECT
          NO_MUNICIPIO_PROVA                                   AS municipio,
          Q006, Q005, Q001, Q002,
          TP_FAIXA_ETARIA                                      AS faixa_etaria,
          TP_SEXO, TP_COR_RACA,
          (TP_PRESENCA_CN = 1 AND TP_PRESENCA_CH = 1
           AND TP_PRESENCA_LC = 1 AND TP_PRESENCA_MT = 1)::INT AS completou
        FROM read_csv('{raw_path}', delim=';')
        WHERE NO_MUNICIPIO_PROVA IN ('{lista}')
    """
    return duckdb.query(q).to_df()


def construir_features(df):
    """Reconstrói as features do pipeline a partir dos códigos brutos."""
    out = pd.DataFrame(index=df.index)
    out["municipio"] = df["municipio"]
    out["completou"] = df["completou"].astype(int)

    qtd_pessoas = pd.to_numeric(df["Q005"], errors="coerce")
    renda = df["Q006"].map(RENDA_MAP)
    out["qtd_pessoas_moram_residencia"] = qtd_pessoas
    out["renda_per_capita"] = renda / qtd_pessoas

    nivel_pai = df["Q001"].map(EDUC_MAP)
    nivel_mae = df["Q002"].map(EDUC_MAP)
    out["nivel_educacional_pais"] = (nivel_pai + nivel_mae) / 2

    out["faixa_etaria"] = pd.to_numeric(df["faixa_etaria"], errors="coerce")
    out["sexo_M"] = (df["TP_SEXO"] == "M").astype(int)

    cor = pd.to_numeric(df["TP_COR_RACA"], errors="coerce").map(COR_RACA_MAP)
    for d in COR_DUMMIES:
        out[d] = (cor == d.replace("cor_raca_", "")).astype(int)

    return out


def diagnostico_completude(feat):
    """Taxa de completude por cidade × quintil LOCAL de renda per capita.

    Quintis calculados DENTRO de cada município (não no pool), como o rótulo
    da tabela do paper afirma. Empates de renda são desfeitos por ordem
    (rank method="first") para garantir grupos locais de tamanho igual —
    assim a taxa geral da cidade é a média simples dos cinco quintis.
    """
    d = feat.dropna(subset=["renda_per_capita"]).copy()
    d["quintil_renda"] = (
        d.groupby("municipio", group_keys=False)["renda_per_capita"]
         .apply(lambda s: pd.qcut(s.rank(method="first"), 5,
                                  labels=["Q1", "Q2", "Q3", "Q4", "Q5"]))
    )
    # Self-check: quintis locais equilibrados (±1) e coerentes com a média.
    tam = d.groupby(["municipio", "quintil_renda"], observed=True).size()
    assert (tam.groupby("municipio").max() - tam.groupby("municipio").min() <= 1).all(), \
        "quintis locais desequilibrados"
    tabela = (d.groupby(["municipio", "quintil_renda"], observed=True)["completou"]
                .mean().mul(100).round(1).unstack())
    geral = d.groupby("municipio")["completou"].mean().mul(100).round(1)
    tabela["Geral"] = geral

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    tabela.to_csv(OUTPUT_DIR / "selecao_completude.csv")

    plt.figure(figsize=(8, 4.5))
    sns.heatmap(tabela.drop(columns="Geral"), annot=True, fmt=".0f",
                cmap="RdYlGn", vmin=40, vmax=90, cbar_kws={"label": "% completude"})
    plt.title("Taxa de completude por cidade × quintil de renda per capita")
    plt.ylabel("Município")
    plt.xlabel("Quintil local de renda per capita (inscritos)")
    plt.tight_layout()
    plt.savefig(OUTPUT_DIR / "selecao_completude.png", dpi=150)
    plt.close()
    return tabela


def ajustar_modelo(feat):
    """Logística de completude: pooled + dummies de cidade."""
    d = feat.dropna(subset=BASE_FEATURES).copy()
    cidade_dummies = pd.get_dummies(d["municipio"], prefix="cid", drop_first=True)
    X = pd.concat([d[BASE_FEATURES], cidade_dummies], axis=1).astype(float)
    y = d["completou"].values
    modelo = LogisticRegression(max_iter=1000, penalty=None)
    modelo.fit(X.values, y)
    return modelo, list(X.columns), float(y.mean())


def gravar_pesos(modelo, feat_cols, taxa_media):
    """Aplica o modelo aos CSVs de análise e grava peso_selecao estabilizado."""
    resumo = []
    for cidade, slug in CIDADES.items():
        for limiar in ("mediana", "q1", "q3"):
            caminho = PSM_DIR / slug / f"dataframe_{limiar}_{slug}.csv"
            if not caminho.exists():
                continue
            df = pd.read_csv(caminho, index_col=0)
            X = pd.DataFrame(0.0, index=df.index, columns=feat_cols)
            for c in BASE_FEATURES:
                X[c] = df[c].values
            col_cid = f"cid_{cidade}"
            if col_cid in feat_cols:
                X[col_cid] = 1.0
            p = modelo.predict_proba(X[feat_cols].values)[:, 1]
            # IPW estabilizado de seleção: P(S=1) / P̂(S=1|X)
            df["peso_selecao"] = taxa_media / p
            df.to_csv(caminho)
            if limiar == "mediana":
                resumo.append((cidade, len(df), p.min(), p.mean(),
                               df["peso_selecao"].min(), df["peso_selecao"].max()))
    return resumo


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    # interim = raw já convertido para UTF-8 (o mesmo que o pipeline principal lê).
    ap.add_argument("--raw-path",
                    default=str(ROOT / "data" / "interim" / "MICRODADOS_ENEM_2023.csv"))
    args = ap.parse_args()

    print(f"Lendo inscritos (sem filtro de presença) de: {args.raw_path}")
    bruto = carregar_inscritos(args.raw_path)
    print(f"  Inscritos nas 5 cidades: {len(bruto):,}")
    feat = construir_features(bruto)

    print("\n=== Completude por cidade (todos os inscritos) ===")
    print((feat.groupby("municipio")["completou"]
              .agg(["size", "mean"]).assign(mean=lambda x: (x["mean"]*100).round(1))))

    print("\n=== Diagnóstico cidade × quintil de renda (% completude) ===")
    tabela = diagnostico_completude(feat)
    print(tabela.to_string())

    modelo, feat_cols, taxa_media = ajustar_modelo(feat)
    print(f"\nModelo de completude ajustado. Taxa média de completude: {taxa_media:.3f}")
    coefs = dict(zip(feat_cols, modelo.coef_[0].round(4)))
    print("Coeficientes (log-odds):")
    for c in BASE_FEATURES:
        print(f"  {c:32s} {coefs[c]:+.4f}")

    print("\n=== Gravando pesos de seleção nos CSVs de análise ===")
    resumo = gravar_pesos(modelo, feat_cols, taxa_media)
    print(f" {'Cidade':14s} {'N':>6s} {'P̂min':>7s} {'P̂méd':>7s} {'w min':>7s} {'w max':>7s}")
    for cidade, n, pmin, pmean, wmin, wmax in resumo:
        print(f" {cidade:14s} {n:6d} {pmin:7.3f} {pmean:7.3f} {wmin:7.3f} {wmax:7.3f}")

    # Self-check: pesos finitos e positivos em todos os CSVs principais.
    for cidade, slug in CIDADES.items():
        df = pd.read_csv(PSM_DIR / slug / f"dataframe_mediana_{slug}.csv", index_col=0)
        w = df["peso_selecao"]
        assert w.notna().all() and (w > 0).all() and np.isfinite(w).all(), \
            f"peso_selecao inválido em {cidade}"
    print("\nSelf-check OK: pesos finitos e positivos em todas as cidades.")
    print(f"Outputs: {OUTPUT_DIR}/selecao_completude.{{csv,png}} + coluna peso_selecao nos CSVs.")


if __name__ == "__main__":
    main()
