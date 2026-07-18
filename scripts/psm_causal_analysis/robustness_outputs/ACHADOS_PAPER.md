# Achados para o Paper — Síntese Pós-Pivot (5 Cidades)

**Data:** 2026-07-03 (substitui integralmente a versão de 2026-02-27)
**Manuscrito:** `paper/reproducible-research-elsevier/manuscript/src/` — **fonte de verdade**
**Cidades:** Jundiaí/SP · Londrina/PR · Caruaru/PE · Sobral/CE · Imperatriz/MA

> ⚠️ **A versão anterior deste documento (2026-02-27) era PRÉ-PIVOT** e foi descartada:
> mediação por educação dos pais (33–45%), narrativa Sobral-milagre, Rosenbaum Γ e SE de
> Abadie-Imbens eram artefatos de especificação (educ_pais é confundidor pré-tratamento,
> não mediador). Nenhum número daquela versão vale. Este documento reflete a análise
> corrigida (re-análise de jun/2026 + resposta à revisão externa de 2026-06-21).

---

## Como reproduzir os números

Os CSVs de output são **gitignorados** (`*.csv`); a fonte canônica são os scripts.
Rodar de dentro de `scripts/psm_causal_analysis/`:

| Análise | Script | Output |
|---|---|---|
| Efeito principal + robustez (ebal, household size, seleção) + diagnósticos | `psm_main_effect.R` | `main_effect_summary.csv`, `balance_weighting_smd.csv`, `weighting_diagnostics.csv`, `balance_*.png` |
| Mediação (bens duráveis) | `psm_mediation.R` | `mediacao_*.png` |
| Sensibilidade da mediação (medsens ρ) + limiares Q1/Q3 | `psm_mediation_robustness.R` | `medsens_*.png`, `limiar_*.png` |
| Sensibilidade a confundimento (sensemakr, OLS) | `psm_robustness.R` | `sensemakr_*.png` |
| Sensibilidade sobre regressão PONDERADA (ebal) | `psm_robustness_weighted.R` | `sensemakr_weighted.csv` |
| Bootstrap 2 etapas da SE do AIPW | `psm_aipw_bootstrap.R` | (stdout) |
| Pesos de seleção + completude por quintil local | `../data_preparation/selection_weights.py` | `selecao_completude.{csv,png}` + coluna `peso_selecao` nos CSVs das cidades |

---

## 1. Efeito principal (ATE, pontos no ENEM) — Tabela 3 do paper

Estimador primário: AIPW (weighted g-computation, pesos ATE via GLM, SE HC3).

| Cidade | AIPW [IC 95%] | DP | AIPW+seleção | PSM | OLS |
|---|---|---|---|---|---|
| Jundiaí/SP    | 32.4 [23.3, 41.5] | 0.37 | 30.6 [19.9, 41.3] | 37.5 | 33.7 |
| Londrina/PR   | 34.3 [28.5, 40.0] | 0.38 | 31.5 [24.5, 38.4] | 33.7 | 36.2 |
| Caruaru/PE    | 35.6 [30.7, 40.5] | 0.39 | 35.4 [30.4, 40.4] | 39.7 | 35.2 |
| Sobral/CE     | 34.7 [28.0, 41.4] | 0.33 | 34.7 [27.8, 41.5] | 39.7 | 35.5 |
| Imperatriz/MA | 35.0 [30.2, 39.7] | 0.37 | 33.8 [29.0, 38.7] | 36.3 | 35.6 |

*→ Para o paper: ~metade do gap bruto within-city (56–72 pts / 0.60–0.72 DP) sobrevive ao
ajuste, assentando em ≈0.37 DP consistente nas 5 cidades. Correção de seleção move ≤~3 pts.
PSM = 1:1 NN COM reposição, ajuste de viés. Concordância AIPW≈PSM≈OLS = robustez de
especificação (distinta de robustez a confundimento não-observado, §5 abaixo).*

## 2. Diagnósticos da ponderação — Table S5

| Cidade | ESS C/T (GLM) | PS range | max \|SMD\| pós-GLM | AIPW ebal [IC] |
|---|---|---|---|---|
| Jundiaí    | 1454/384  | [0.011, 0.926] | **0.459** (educ_pais) | 32.8 [26.4, 39.1] |
| Londrina   | 2121/1054 | [0.026, 0.911] | **0.216** (educ_pais) | 35.2 [30.0, 40.4] |
| Caruaru    | 2384/2117 | [0.072, 0.963] | 0.035 | 35.3 [30.5, 40.1] |
| Sobral     | 1924/1174 | [0.050, 0.981] | 0.047 | 35.5 [29.2, 41.7] |
| Imperatriz | 2848/2270 | [0.064, 0.924] | 0.025 | 35.4 [30.8, 40.0] |

*→ Para o paper (achado de 2026-07-03): o GLM-IPW **não** balanceia educ_pais em
Jundiaí/Londrina — reportado honestamente em Results + Methods. Contenção: (i) DR via
outcome model interagido; (ii) entropy balancing (max|SMD|=0 por construção) move ≤1 pt;
(iii) PSM balanceia (max 0.097, Table S2) e OLS concorda. NUNCA afirmar "|SMD|<0.1 pós
weighting" sem qualificar.*

## 3. Bootstrap 2 etapas da SE — Table S4

SE bootstrap (B=1000, re-estima weightit+lm) ≤0.2 pts das HC3 em todas as cidades
(Jundiaí: 4.46 vs 4.66 — bootstrap até menor). HC3 não é anticonservadora.

## 4. Mediação por bens duráveis — Tabela 4 + Table S7

Decomposição sobre os modelos **OLS** (Total = coluna OLS da Tabela 3; declarado no texto).

| Cidade | ACME [IC] | Prop. mediada | ρ crítico (medsens) |
|---|---|---|---|
| Jundiaí    | 2.5 [0.6, 4.4] | 8% [2, 14]  | 0.05 |
| Londrina   | 2.2 [0.9, 3.5] | 6% [2, 10]  | <0.05 |
| Caruaru    | 7.3 [5.6, 9.0] | 21% [16, 27] | 0.10 |
| Sobral     | 3.9 [2.0, 5.7] | 11% [6, 17] | 0.05 |
| Imperatriz | 4.7 [3.4, 6.1] | 13% [9, 17] | 0.05 |

*→ Para o paper: ~10% mediado (mediana; 6–21%), efeito 79–94% direto. O ρ crítico é baixo
(frágil), mas a violação plausível (riqueza familiar → bens E nota) INFLA o ACME → canal
material verdadeiro ainda menor — reforça a tese. NÃO ler como "lower bound" (duas
distorções opostas: erro de medição atenua × estoque/confundimento infla); ler como "canal
via bens medidos". Mediador é estoque (acumulado com renda passada) — downstream aproximado,
direção conservadora. Robustez a limiar: ACME/proporção estáveis em Q1/mediana/Q3
(`limiar_*.png`).*

## 5. Sensibilidade a confundimento não-observado (sensemakr, OLS) — Tabela 5

| Cidade | RV(q=1) | Ajustado @ 1× educ_pais |
|---|---|---|
| Jundiaí    | 16.9% | −2.1 [−8.5, 4.4] — zera |
| Londrina   | 17.5% | −0.7 [−6.1, 4.7] — zera |
| Caruaru    | 17.3% | +5.0 [−0.0, 9.9] — borderline |
| Sobral     | 15.5% | −11.4 [−17.8, −5.0] — inverte |
| Imperatriz | 17.5% | +13.1 [8.5, 17.7] — sobrevive |

*→ Para o paper: frágil em 3/5, borderline 1, sobrevive 1 — "frágil mas heterogéneo",
NÃO dizer "1× zera em todas". Conduzido sobre o benchmark OLS (declarado; OLS acompanha
AIPW em ≤2 pts). Habilidade: child-specific residual = confundidor fraco no tratamento
(premissa argumentada, NÃO "bound demonstrado"); dotação herdada = componente do fundo
familiar, não objeção separada. Rosenbaum descartado (com reposição viola pares
independentes; sem reposição destrói balanceamento, SMD até 1.0) — S3.*

### 5b. Sensemakr sobre a regressão PONDERADA (ebal) — Table S8 (rodada 2, 2026-07-03)

| Cidade | Est. WLS-ebal | RV(q=1) | Ajustado @ 1× educ_pais |
|---|---|---|---|
| Jundiaí    | 32.8 | 18.9% | −1.6 [−7.1, 3.8] — zera |
| Londrina   | 35.2 | 19.4% | −1.1 [−5.7, 3.5] — zera |
| Caruaru    | 35.3 | 19.0% | +8.2 [3.7, 12.7] — atenua |
| Sobral     | 35.5 | 17.4% | −4.4 [−10.1, 1.2] — zera |
| Imperatriz | 35.4 | 18.6% | +14.2 [9.9, 18.5] — sobrevive |

*→ Para o paper: fecha a objeção "RV do OLS não se transfere ao estimando ponderado"
(revisão 2ª rodada, Overall 3): RVs até um pouco maiores (17–19%) e mesmo padrão
qualitativo → a fragilidade NÃO é artefato do benchmark não-ponderado.*

## 5c. Calibração de política (§5.4, rodada 2)

Contraste do estimando: mediana de renda per capita dos tratados = **2.5–3.6×** a dos
controles (gap R$495–2.392/pessoa/mês; medianas pc: Jundiaí R$1.540, Londrina R$1.155,
Caruaru/Imperatriz R$550, Sobral R$440). Transferência escala-Bolsa Família (R$600/domicílio
≈ R$150 pc em família de 4) cobre **~6% (Jundiaí) a ~30% (Sobral)** dessa distância.
Âncoras: Dahl & Lochner 2012 (~0.06 DP por US$1.000/ano, quase-experimental);
García & Saavedra 2017 (meta-análise CCT: efeitos pequenos/nulos em aprendizagem);
Glewwe & Kassouf 2012 (Bolsa Família: matrícula/progressão, não notas).
*→ Responde "0.37 DP não é pequeno": como efeito educacional não é; como alavanca de
transferência é — a dose factível rende centésimos de DP. Conclusão de política agora
ancorada em números, não em adjetivo.*

## 6. Robustez: household size no adjustment set — Table S6

AIPW + qtd_pessoas: Jundiaí 33.4 · Londrina 33.8 · Caruaru 40.5 · Sobral 38.7 ·
Imperatriz 40.0. *→ S/SE ±1 pt; NE sobe 4–5 pts; nunca encolhe → exclusão do spec
primário é conservadora.*

## 7. Seleção por completude (quintis LOCAIS de renda) — Tabela 2

| Cidade | Q1 | Q5 | Geral | Q5−Q1 |
|---|---|---|---|---|
| Jundiaí    | 59.4 | 87.1 | 74.1 | +27.7 |
| Londrina   | 56.0 | 82.6 | 69.6 | +26.6 |
| Caruaru    | 67.2 | 79.2 | 72.3 | +12.0 |
| Sobral     | 66.7 | 80.9 | 72.8 | +14.2 |
| Imperatriz | 64.6 | 75.5 | 68.6 | +10.9 |

*→ Para o paper: quintis DENTRO de cada município (corrigido em 2026-07-03; antes eram
pooled — bug apontado pela revisão). Geral = média dos quintis por construção. Gradiente
mais íngreme no S/SE (+27/28pp) que no NE (+11/14pp). Correção IPW de completude move as
estimativas ≤~3 pts (§1).*

## 8. Narrativa (lembretes de enquadramento)

- **Manchete:** importância preditiva ≠ importância causal/de política. Renda domina o
  XGBoost (gain 0.33, ~2.6× o 2º), mas a pegada causal é ~0.37 DP, quase não passa pelos
  bens medidos e é frágil a confundimento tipo fundo-familiar.
- **"Non-material" sempre hedgeado:** o efeito direto é *não medido* — consistente com
  vantagem não-material (capital cultural etc.), mas inclui possivelmente insumos comprados
  (escola privada, cursinho) que o mediador não capta.
- **Política condicional/a fortiori:** estimando = posição relativa, não dose-resposta de
  transferência; se parte do efeito for fundo familiar, transferir renda faz *ainda menos*.
- **Escola:** parte mediador (comprada com renda), parte conduíte de confundimento
  (sorting por background) — ver DAG (Fig. 3 do paper).
