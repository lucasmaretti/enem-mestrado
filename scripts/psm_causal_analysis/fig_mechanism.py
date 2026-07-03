#!/usr/bin/env python3
"""
Figura 2 (inglês): por onde passa o efeito da renda — quase tudo é DIRETO.
Barras empilhadas por cidade: efeito direto (ADE) + indireto via bens (ACME).
Valores do bootstrap seeded de psm_mediation.R (set.seed(123), mediador=
total_bens_residenciais). Substitui a antiga mecanismo.png (que estava em PT).
Saída: paper/drafts/mechanism.png
"""
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt

OUT = Path(__file__).resolve().parent.parent.parent / "paper" / "drafts" / "mechanism.png"

# (cidade, ADE direto, ACME indireto, % mediado) — psm_mediation.R
data = [
    ("Jundiaí (SP)",    31.2, 2.5,  8),
    ("Londrina (PR)",   34.0, 2.2,  6),
    ("Caruaru (PE)",    27.9, 7.3, 21),
    ("Sobral (CE)",     31.6, 3.9, 11),
    ("Imperatriz (MA)", 31.0, 4.7, 13),
]
labels = [d[0] for d in data]
ade = np.array([d[1] for d in data])
acme = np.array([d[2] for d in data])
pct = [d[3] for d in data]

assert (acme / (ade + acme) * 100 < 25).all(), "mediação deveria ser <25% em todas"

DIRECT, INDIRECT = "#2b6ca3", "#e8a24c"
fig, ax = plt.subplots(figsize=(9, 5))
x = np.arange(len(labels))
ax.bar(x, ade, color=DIRECT, label="Direct effect (not via assets)")
ax.bar(x, acme, bottom=ade, color=INDIRECT, label="Mediated via material assets")
for xi, (d, a, p) in zip(x, zip(ade, acme, pct)):
    ax.text(xi, d / 2, f"{d:.0f}", ha="center", va="center", color="white", fontweight="bold")
    ax.text(xi, d + a + 0.8, f"{p}% via assets", ha="center", va="bottom",
            color=INDIRECT, fontsize=9, fontweight="bold")
ax.set_xticks(x, labels)
ax.set_ylim(0, 44)
ax.set_ylabel("Causal effect of above-median income (ENEM points)")
ax.set_title("Where does the income effect run? Almost entirely direct",
             fontsize=13, fontweight="bold", loc="left")
ax.legend(frameon=False, loc="upper right", fontsize=9)
ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.savefig(OUT, dpi=150, bbox_inches="tight")
print("saved:", OUT)
