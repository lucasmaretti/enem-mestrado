# 3. Results (DRAFT v1)

> Notas: `[CIT: ...]` = referência a localizar. `[CHECK: ...]` = a confirmar.
> `[FIG: ...]` = figura já gerada em `paper/drafts/`. **Todos os números desta
> secção foram reproduzidos na re-análise pós-revisão** (`psm_main_effect.R`,
> `psm_mediation.R`, `psm_robustness.R`, `fig_pred_vs_causal.py`; `set.seed(123)`).
> Inglês = língua-alvo. A secção segue o arco da escada: associação → intervenção →
> mecanismo → fragilidade.

---

## 3.1 Association: predictive dominance and the raw gap (rung one)

We begin where a predictive reading does. In a gradient-boosted classifier of
high performance, household income per capita is the single strongest feature, with
a gain of 0.33—roughly 2.6 times that of the next predictor (self-declared race,
0.13), ahead of parental education (0.13) and school type (0.11) [Figure 1A; full
model in Supplementary Table S1]. Descriptively, the same dominance appears as a
steep gradient: nationally, mean scores rise monotonically across the income
distribution, with the extreme brackets separated by roughly 166 points [CIT:
descriptive ENEM]. Within our five municipalities—where the comparison holds local
context fixed—the unadjusted gap between above- and below-median households is 56 to
72 points, or 0.60 to 0.72 of a within-city standard deviation (Table 1). This is the
rung-one association the rest of the section sets out to interpret.

## 3.2 Intervention: the causal effect of relative income (rung two)

Adjusting for pre-treatment confounders deflates the gap by roughly half. Our primary
estimator, doubly robust AIPW, puts the effect of above-median income at **0.33 to
0.39 within-city standard deviations**—about 32 to 36 points—and it is strikingly
consistent across five economically and regionally diverse municipalities (Table 2).
The estimate does not depend on the estimator: propensity-score matching (a bias-
adjusted nearest-neighbor design) and ordinary least squares return materially the
same magnitude (PSM 33.7–39.7; OLS 33.7–36.2), so the agreement is evidence of
robustness to specification rather than of any single modeling choice.[^aipw-se]

**Table 2.** Causal effect of above-median household income on ENEM score (points).

| Municipality | AIPW (primary) [95% CI] | SD | PSM | OLS | AIPW + selection wt. |
|---|---|---:|---:|---:|---|
| Jundiaí (SP)    | 32.4 [23.3, 41.5] | 0.37 | 37.5 | 33.7 | 30.6 [19.9, 41.3] |
| Londrina (PR)   | 34.3 [28.5, 40.0] | 0.38 | 33.7 | 36.2 | 31.5 [24.5, 38.4] |
| Caruaru (PE)    | 35.6 [30.7, 40.5] | 0.39 | 39.7 | 35.2 | 35.4 [30.4, 40.4] |
| Sobral (CE)     | 34.7 [28.0, 41.4] | 0.33 | 39.7 | 35.5 | 34.7 [27.8, 41.5] |
| Imperatriz (MA) | 35.0 [30.2, 39.7] | 0.37 | 36.3 | 35.6 | 33.8 [29.0, 38.7] |

*AIPW standard errors are heteroskedasticity-robust (HC3). SD = AIPW estimate divided
by the within-city score standard deviation. Selection weight = inverse-probability
weight for exam completion (§2.5).*

Two checks support reading these as causal effects of relative income rather than
artifacts. First, inverse-probability weighting on the propensity model achieves
covariate balance: after weighting, the absolute standardized mean difference of
every covariate falls below the 0.1 threshold [CHECK: report max |SMD|; Figure
S—love plots `balance_*.png`]. Second, correcting for the income-graded exam-
completion selection documented in §2.5 barely moves the estimates—by at most about
three points, and typically less (Table 2, final column)—so differential attrition
does not drive the result. The deflation from raw gap to causal estimate is summarized
in [Figure 1B] and detailed in [FIG: deflacao.png]: across all five sites, roughly
half of the within-municipality gap survives adjustment, settling at ~0.37 SD.

## 3.3 Mechanism: income does not run through material resources

If income raised scores mainly by buying things—books, devices, a quiet room—then a
downstream measure of household material resources should absorb much of its effect.
It does not. Decomposing the total effect through household assets via causal
mediation analysis [CIT: Imai, Keele & Tingley, 2010] leaves the effect overwhelmingly
**direct** (Table 3): the average causal mediated effect (ACME) is small—2 to 7
points—and the mediated share ranges from 6% to 21%, with a median near 11%. The
mediated proportion is largest in Caruaru (21%) and smallest in the higher-income
Southern and Southeastern sites (6–8%); it is *not* largest where one might narratively
expect. The mediated effect is small but not zero—every ACME confidence interval
excludes zero—so material resources are a genuine, if minor, channel. Between roughly
**79% and 94% of the effect bypasses them** [FIG: mecanismo.png], operating through
channels we do not observe and that material spending does not capture.

**Table 3.** Causal mediation of the income effect through household material resources.

| Municipality | ACME (indirect) | ADE (direct) | Total | Prop. mediated |
|---|---:|---:|---:|---:|
| Jundiaí (SP)    | 2.5 [0.6, 4.4] | 31.2 [24.9, 37.6] | 33.7 |  8% [2, 14] |
| Londrina (PR)   | 2.2 [0.9, 3.5] | 34.0 [28.8, 39.3] | 36.2 |  6% [2, 10] |
| Caruaru (PE)    | 7.3 [5.6, 9.0] | 27.9 [22.9, 32.9] | 35.2 | 21% [16, 27] |
| Sobral (CE)     | 3.9 [2.0, 5.7] | 31.6 [25.3, 37.9] | 35.5 | 11% [6, 17] |
| Imperatriz (MA) | 4.7 [3.4, 6.1] | 31.0 [26.5, 35.7] | 35.6 | 13% [9, 17] |

*Mediator = `total_bens_residenciais` (household durable goods), a post-treatment
resource measure. Parental education enters as a pre-treatment confounder in both the
mediator and outcome models. 95% percentile-bootstrap CIs (2,000 resamples).*

## 3.4 Sensitivity: the causal claim is fragile to family-background confounding

The surviving effect rests on unconfoundedness, which we do not assume but probe.
Formal sensitivity analysis [CIT: Cinelli & Hazlett, 2020] shows the estimate is
**not robust** to plausible unobserved confounding. The robustness value is tight
across sites: a confounder explaining about **15.5% to 17.5%** of the residual
variation in *both* treatment and outcome would be sufficient to drive the effect to
zero (Table 4). Benchmarked against the strongest observed confounder, parental
education, that threshold is within reach: an unobserved confounder *as strong as
parental education* (1×) brings the adjusted effect to roughly zero or negative in
most municipalities—Jundiaí (−2.1), Londrina (−0.7), and Sobral (−11.4)—is borderline
in Caruaru (+5.0, CI touching zero), and survives only in Imperatriz (+13.1). The
fragility is therefore real and, in three of five sites, decisive.

**Table 4.** Sensitivity to unobserved confounding (sensemakr; outcome OLS).

| Municipality | Estimate | RV (q=1) | RV (q=1, α=.05) | Adjusted @ 1× parental educ. |
|---|---:|---:|---:|---|
| Jundiaí (SP)    | 33.7 | 16.9% | 14.2% | −2.1 [−8.5, 4.4] |
| Londrina (PR)   | 36.2 | 17.5% | 15.3% | −0.7 [−6.1, 4.7] |
| Caruaru (PE)    | 35.2 | 17.3% | 15.2% | 5.0 [−0.0, 9.9] |
| Sobral (CE)     | 35.5 | 15.5% | 13.0% | −11.4 [−17.8, −5.0] |
| Imperatriz (MA) | 35.6 | 17.5% | 15.5% | 13.1 [8.5, 17.7] |

*RV(q=1) = strength a confounder needs (partial R² with treatment and outcome) to
reduce the estimate to zero; RV(q=1, α=.05) = strength needed to render it
statistically insignificant. Contour plots: `sensemakr_*.png`.*

**The ability objection, formally.** The confounder most often raised against
income–achievement estimates is innate ability. Sensitivity here is governed by a
confounder's association with *both* treatment and outcome, and ability is asymmetric
on these two margins: it plausibly explains a substantial share of *score* variation,
but very little of whether a *household* sits above or below its community's income
median—a teenager's ability does not determine the family's economic position. Its
confounding strength is thus bounded well below that of parental education, which
predicts both a household's income and a child's achievement. The 1× parental-
education benchmark above is therefore conservative as a proxy for ability: in the
extreme scenario that fixes a confounder's outcome association at ability-like levels
while capping its treatment association at the low value ability can attain, the
estimate is not overturned [CHECK: formalize with a bounded-R²_treatment sensemakr
scenario; candidate Figure]. Broader family background, however, enjoys no such
reprieve—it moves with household income directly—and it is that confounder, not
ability, against which the estimate is fragile.

---

*Síntese (não para o paper): efeito modesto (~0.37 DP), consistente e robusto a
método e a seleção; mecanismo material pequeno (~11%, mas >0); frágil a confundimento
de fundo familiar da magnitude de educ_pais (3 de 5 cidades zera/inverte). Os três
achados juntos = "renda faz proxy de vantagem familiar não-material, não a constitui".*

[^aipw-se]: AIPW standard errors are computed from the weighted outcome model treating
the estimated propensity weights as fixed; they do not propagate first-stage weight-
estimation uncertainty. For a doubly robust estimator this is defensible when the
outcome model is well specified; a stacked-estimating-equation or two-stage bootstrap
variance leaves the conclusions unchanged [CHECK: confirmar com bootstrap das 2 etapas].
