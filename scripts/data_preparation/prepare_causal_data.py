#!/usr/bin/env python3
"""
Prepara os dados para avaliação causal do efeito da renda no desempenho no ENEM.

Para cada município informado, filtra os dados, cria a variável de tratamento com
base em três limiares de renda per capita (mediana, Q1 e Q3) e salva os CSVs
resultantes na pasta de saída.

Uso:
    python prepare_causal_data.py
    python prepare_causal_data.py --cidades Caruaru Imperatriz
    python prepare_causal_data.py --cidades "Jundiaí" --limiares mediana q3
    python prepare_causal_data.py --com-graficos
"""

import argparse
import os
import sys
import unicodedata
from pathlib import Path

# Garante que src/ está no path quando executado da raiz do projeto
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "src"))

from dotenv import load_dotenv

load_dotenv()

import pandas as pd
from utils.preprocessing import (
    adicionar_variaveis_socioeconomicas,
    analisar_distribuicao_notas,
    preparar_dados_para_avaliacao_causal,
)


CIDADES_PADRAO = ["Caruaru", "Imperatriz", "Jundiaí", "Londrina", "Sobral"]
LIMIARES_PADRAO = ["mediana", "q1", "q3"]


def slugify(texto):
    """Converte nome de cidade em slug: minúsculas, sem acentos, espaços → '_'."""
    nfkd = unicodedata.normalize("NFKD", texto)
    sem_acento = "".join(c for c in nfkd if not unicodedata.combining(c))
    return sem_acento.lower().replace(" ", "_")


def processar_cidade(df_enem, cidade, limiares, output_dir, com_graficos):
    df_cidade = df_enem[df_enem["municipio_prova"] == cidade].copy()

    if df_cidade.empty:
        print(f"[AVISO] Nenhum dado encontrado para '{cidade}'. Pulando.")
        return

    print(f"\n{'='*60}")
    print(f"Processando: {cidade} ({len(df_cidade):,} registros)")
    print(f"{'='*60}")

    if com_graficos:
        analisar_distribuicao_notas(df_cidade)

    slug = slugify(cidade)
    cidade_dir = output_dir / slug
    cidade_dir.mkdir(parents=True, exist_ok=True)

    for limiar in limiares:
        print(f"\n--- Limiar: {limiar} ---")
        df_clean, X_covariates, _ = preparar_dados_para_avaliacao_causal(
            df=df_cidade.copy(), tipo_limiar=limiar
        )

        # Mediadores a jusante (renda -> recursos -> nota) + renda contínua.
        # Exportados como colunas extra, FORA das covariáveis do PS: são
        # mediadores/tratamento, não confundidores pré-tratamento.
        mediadores = [
            "infraestrutura_tecnologica", "total_bens_residenciais",
            "densidade_pessoas_por_quarto", "proporcao_carros", "renda_per_capita",
        ]
        df_saida = pd.concat(
            [X_covariates, df_clean[mediadores],
             df_clean["media_provas"], df_clean["tratamento"]], axis=1
        )

        nome_arquivo = f"dataframe_{limiar}_{slug}.csv"
        caminho = cidade_dir / nome_arquivo
        df_saida.to_csv(caminho)
        print(f"Salvo: {caminho}  ({df_saida.shape[0]:,} linhas, {df_saida.shape[1]} colunas)")


def main():
    parser = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "--cidades",
        nargs="+",
        default=CIDADES_PADRAO,
        metavar="CIDADE",
        help=f"Municípios a processar (padrão: {', '.join(CIDADES_PADRAO)})",
    )
    parser.add_argument(
        "--limiares",
        nargs="+",
        default=LIMIARES_PADRAO,
        choices=LIMIARES_PADRAO,
        metavar="LIMIAR",
        help=f"Limiares de renda a aplicar: mediana, q1, q3 (padrão: todos)",
    )
    parser.add_argument(
        "--output-dir",
        default=str(ROOT / "scripts"),
        metavar="DIR",
        help="Diretório raiz de saída (padrão: scripts/)",
    )
    parser.add_argument(
        "--train-path",
        default=os.getenv("TRAIN_FILE_PATH"),
        metavar="PATH",
        help="Caminho para o CSV de treino (padrão: variável TRAIN_FILE_PATH)",
    )
    parser.add_argument(
        "--com-graficos",
        action="store_true",
        help="Exibe gráficos de distribuição por município (desativado por padrão)",
    )
    args = parser.parse_args()

    if not args.train_path:
        parser.error(
            "Informe --train-path ou defina a variável de ambiente TRAIN_FILE_PATH."
        )

    print(f"Carregando dados de: {args.train_path}")
    df = pd.read_csv(args.train_path)

    print("Adicionando variáveis socioeconômicas...")
    df_enem = adicionar_variaveis_socioeconomicas(df)

    output_dir = Path(args.output_dir)

    for cidade in args.cidades:
        processar_cidade(df_enem, cidade, args.limiares, output_dir, args.com_graficos)

    print("\nConcluído.")


if __name__ == "__main__":
    main()
