# 2. Data and Study Design (DRAFT v1)

> Notas: `[CIT: ...]` = referência a localizar/confirmar (não inventar).
> `[CHECK: ...]` = número/facto a confirmar antes de finalizar. Números das
> tabelas verificados nos `dataframe_mediana_*.csv` (amostra analítica pós-completude).
> Inglês = língua-alvo.

---

## 2.1 Data source

We use the public microdata from the 2023 *Exame Nacional do Ensino Médio* (ENEM),
released by Brazil's National Institute for Educational Studies and Research (INEP)
[CIT: INEP ENEM 2023 microdata]. The file records, for each of roughly 3.9 million
registrants, performance on the exam's knowledge-area components and essay, together
with a socioeconomic questionnaire completed at enrollment. The questionnaire is the
source of our treatment and control variables; it is self-reported, a point we
return to in discussing the study's limitations. Throughout, the outcome is
`media_provas`, the candidate's simple mean across the five ENEM components—the four
knowledge areas (natural sciences, humanities, languages, and mathematics) and the
essay—a continuous and approximately normal measure (national mean ≈ 540, SD ≈ 95)
[CIT: descriptive ENEM 2023].

## 2.2 A within-municipality, multi-site design

The economic meaning of a given household income is local: the same nominal income
buys different living standards, faces different labor markets, and sits in
different supplies of schooling across Brazil's municipalities [CIT: regional
inequality Brazil]. Pooling candidates nationally and splitting them at a single
income threshold would therefore conflate *region* with *income*—a poor household in
São Paulo and a comfortable one in Maranhão could fall on the same side of a national
cut. We avoid this by working **within municipalities**: in each site we define
economic advantage relative to that municipality's own income distribution, holding
the local cost of living, labor market, and school supply fixed by construction.

We analyze five municipalities chosen to span the national income range while
varying regional context: Jundiaí (São Paulo, Southeast), Londrina (Paraná, South),
and three Northeastern cities—Caruaru (Pernambuco), Sobral (Ceará), and Imperatriz
(Maranhão). The set runs from a high-income Southeastern industrial center to a
lower-income Northeastern one, with the mean ENEM score falling monotonically along
that gradient (Table 1). We stress that this is **not** a nationally representative
sample, and we make no pooled, population-level claim. Instead the design treats each
municipality as an independent replication of the same causal question: convergence
of the estimate across five heterogeneous sites is our robustness argument, traded
deliberately against the fragile external validity of a single pooled estimate. We
return to the limits of this generalizability in the discussion.

## 2.3 Treatment, outcome, and adjustment set

**Treatment.** Within each municipality, a candidate is treated if household income
*per capita*—reported household income divided by the number of residents—exceeds the
**local median**, and is a control otherwise. Binarizing a continuous variable
discards information, and we read the resulting estimand accordingly: the effect of
moving from the lower to the upper half of a community's income distribution, i.e. of
*relative* economic advantage, not of a marginal real, and not of any particular
income level. The cost of this simplification, and the alternative of a dose-response
specification, are discussed in §[limitations].

**Outcome.** `media_provas`, the candidate's mean ENEM component score, in points;
we also report effects in within-municipality standard-deviation units to ease
comparison across sites with different score dispersions (Table 1).

**Adjustment set.** Our covariates are restricted to genuinely **pre-treatment**
characteristics—those fixed before, and so not caused by, current household income:
age band (`faixa_etaria`), sex (`sexo`), self-declared race (`cor_raca`), and
**parental education** (`nivel_educacional_pais`, a 0–5 schooling scale). The
treatment of parental education is deliberate and consequential. A parent's
schooling is determined decades before a household's current income and cannot be a
downstream effect of it; it is therefore a pre-treatment **confounder**, to be
adjusted for, and not a *mediator* of the income effect. Conditioning on it as if it
were a channel—as some treatments of these data do—amounts to controlling away part
of the very confounding the design must address. We exclude from the adjustment set
all variables that plausibly lie *downstream* of income, in particular household
material resources (`total_bens_residenciais`): these are candidate **mediators**,
analyzed as such in §[mediation], and adjusting for them here would bias the total
effect we seek.

## 2.4 Analytic samples

Table 1 describes the five analytic samples. Within each municipality, treated and
control groups are of comparable size (the per-capita-income median splits each city
into near-halves), totaling between 3,757 and 6,383 candidates. The final column
reports the **raw within-municipality gap**: the unadjusted mean-score difference
between above- and below-median candidates, which ranges from 56 to 72 points
(roughly 0.6–0.7 local SD). This is the association the analysis sets out to
deflate—the rung-one quantity from which the climb to a causal estimate begins.

**Table 1.** Analytic samples by municipality (ENEM 2023, complete-test-takers).

| Municipality | Region | N | Treated | Control | Mean score | SD | Raw gap |
|---|---|---:|---:|---:|---:|---:|---:|
| Jundiaí (SP)    | Southeast | 3,757 | 1,756 | 2,001 | 586.1 | 87.2 | 61.8 |
| Londrina (PR)   | South     | 5,485 | 2,608 | 2,877 | 569.0 | 91.2 | 65.3 |
| Caruaru (PE)    | Northeast | 5,914 | 2,853 | 3,061 | 553.1 | 92.0 | 58.1 |
| Sobral (CE)     | Northeast | 4,573 | 2,041 | 2,532 | 548.1 | 105.0 | 72.3 |
| Imperatriz (MA) | Northeast | 6,383 | 2,996 | 3,387 | 534.9 | 93.6 | 56.4 |

*Treatment = household income per capita above the local median. Raw gap =
unadjusted mean-score difference (treated − control), in points.*

## 2.5 Exam completion and selection

The analytic samples above are restricted to candidates who completed all exam
components; nationally, on the order of 46% of registrants do not, leaving the exam
blank or attending only one of the two test days. Completion is not random with
respect to the treatment: it is itself income-graded. Across our five municipalities
the overall completion rate ranges from 69% to 74%, but it climbs steeply within
each city from the bottom to the top income quintile—from roughly 53–69% in Q1 to
79–84% in Q5, a gradient of about +14 to +28 percentage points (Table 2). Because
completion is **post-treatment** and correlated with income, simply discarding
non-completers risks a form of selection bias: the analytic sample is a non-random,
income-related subset of the population the estimand concerns.

**Table 2.** Exam-completion rate (%) by within-municipality income quintile.

| Municipality | Q1 | Q2 | Q3 | Q4 | Q5 | Overall | Q5 − Q1 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Jundiaí (SP)    | 55.8 | 58.0 | 65.2 | 74.1 | 83.5 | 74.1 | +27.7 |
| Londrina (PR)   | 52.6 | 58.4 | 64.3 | 71.2 | 81.0 | 69.6 | +28.4 |
| Caruaru (PE)    | 68.4 | 71.0 | 71.9 | 74.8 | 83.4 | 72.3 | +15.0 |
| Sobral (CE)     | 68.9 | 71.0 | 75.5 | 78.1 | 83.2 | 72.8 | +14.3 |
| Imperatriz (MA) | 65.0 | 65.8 | 69.0 | 73.0 | 78.7 | 68.6 | +13.7 |

*Completion = completed all components. The income gradient is itself steeper in the
higher-income Southern and Southeastern cities (+28 pp) than in the Northeastern
ones (+14 pp), where even bottom-quintile completion is comparatively high.*

We address this directly rather than assume it away. We model the probability of
completion as a function of observed characteristics and reweight the analytic
sample by the inverse of that probability, so that the weighted sample reconstructs
the registrant population on observables; the construction is detailed in §[methods]
and its (small) effect on the estimates reported in §[results]. Each analytic file
carries the resulting completion weight (`peso_selecao`), which enters the
selection-corrected estimates of §[results].
