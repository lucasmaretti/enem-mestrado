#!/usr/bin/env python3
"""
Figura (a): importância PREDITIVA (ML) vs. pegada CAUSAL da renda.

Painel A — importância de feature do XGBoost (gain), renda domina (~2.6x o 2o lugar).
           Valores do notebook machine_learning.ipynb (cell 13, output verificado).
Painel B — por cidade, o gap bruto (DP) deflaciona para o efeito causal ajustado (DP);
           ~metade sobrevive, consistente nas 5 cidades, todas ~0.37 DP.

A mensagem: o fator preditivamente dominante tem efeito causal modesto.
Saída: paper/drafts/pred_vs_causal.png
"""
from pathlib import Path

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

HERE = Path(__file__).resolve().parent
OUT = HERE.parent.parent / "paper" / "drafts" / "pred_vs_causal.png"

# --- Painel A: importâncias XGBoost (machine_learning.ipynb cell 13) ---
xgb_importance = {  # ordenado desc
    "Household income (per capita)": 0.334021,
    "Race: white":                  0.131505,
    "Parental education":           0.125543,
    "School type":                  0.105093,
    "Tech infrastructure":          0.044752,
}

# --- Painel B: efeito causal por cidade (raw vs. ajustado, em DP) ---
# Ajustado = AIPW PRIMÁRIO (Tabela 3 do paper; psm_main_effect.R), não OLS —
# ponto 13 da revisão de 2026-06-21: a figura deve mostrar o mesmo estimador
# que o texto chama de primário. Raw gap computado dos dados.
AIPW = {  # pontos ENEM, output de psm_main_effect.R
    "Jundiaí (SP)":    32.4,
    "Londrina (PR)":   34.3,
    "Caruaru (PE)":    35.6,
    "Sobral (CE)":     34.7,
    "Imperatriz (MA)": 35.0,
}

cities = [
    ("Jundiaí (SP)",    "jundiai/dataframe_mediana_jundiai.csv"),
    ("Londrina (PR)",   "londrina/dataframe_mediana_londrina.csv"),
    ("Caruaru (PE)",    "caruaru/dataframe_mediana_caruaru.csv"),
    ("Sobral (CE)",     "sobral/dataframe_mediana_sobral.csv"),
    ("Imperatriz (MA)", "imperatriz/dataframe_mediana_imperatriz.csv"),
]

rows = []
for label, f in cities:
    d = pd.read_csv(HERE / f)
    sd = d["media_provas"].std()
    raw = d.loc[d.tratamento == 1, "media_provas"].mean() - d.loc[d.tratamento == 0, "media_provas"].mean()
    rows.append((label, raw / sd, AIPW[label] / sd))
cdf = pd.DataFrame(rows, columns=["city", "raw_sd", "adj_sd"])

# self-check: renda é a top importância e o ajuste sempre deflaciona
assert max(xgb_importance, key=xgb_importance.get).startswith("Household income")
assert (cdf.adj_sd < cdf.raw_sd).all(), "ajustado deveria ser < bruto"

# --- figura ---
INCOME, MUTED, RAW = "#c0392b", "#b8c0c8", "#7f8c9b"
fig, (axA, axB) = plt.subplots(1, 2, figsize=(12, 4.6))

# Painel A
labels = list(xgb_importance)
vals = [xgb_importance[k] for k in labels]
colors = [INCOME] + [MUTED] * (len(labels) - 1)
y = np.arange(len(labels))[::-1]
axA.barh(y, vals, color=colors)
axA.set_yticks(y, labels)
for yi, v in zip(y, vals):
    axA.text(v + 0.006, yi, f"{v:.2f}", va="center", fontsize=9)
axA.set_xlim(0, 0.40)
axA.set_xlabel("XGBoost feature importance (gain)")
axA.set_title("A. Association — what predicts the score?", fontsize=11, loc="left")
axA.spines[["top", "right"]].set_visible(False)

# Painel B
yb = np.arange(len(cdf))[::-1]
for yi, (_, raw, adj) in zip(yb, cdf.itertuples(index=False)):
    axB.plot([adj, raw], [yi, yi], color="#d0d4d9", lw=2, zorder=1)
axB.scatter(cdf.raw_sd, yb, color=RAW, s=55, zorder=2, label="Raw gap")
axB.scatter(cdf.adj_sd, yb, color=INCOME, s=55, zorder=3, label="Causal effect (adjusted)")
mean_adj = cdf.adj_sd.mean()
axB.axvline(mean_adj, color=INCOME, ls="--", lw=1, alpha=.6)
axB.text(mean_adj, len(cdf) - .35, f"  mean ≈ {mean_adj:.2f} SD", color=INCOME, fontsize=9, va="top")
axB.set_yticks(yb, cdf.city)
axB.set_xlim(0, 0.80)
axB.set_xlabel("Effect of above-median income (within-city SD)")
axB.set_title("B. Intervention — what does income cause?", fontsize=11, loc="left")
axB.legend(frameon=False, loc="center left", fontsize=9)
axB.spines[["top", "right"]].set_visible(False)

fig.suptitle("Predictive dominance, causal modesty: income on the ENEM",
             fontsize=13, y=1.02, x=0.01, ha="left", weight="bold")
fig.tight_layout()
fig.savefig(OUT, dpi=300, bbox_inches="tight")
print("saved:", OUT)
print(cdf.to_string(index=False))
