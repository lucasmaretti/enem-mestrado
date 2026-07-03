# 4. Methods (DRAFT v1)

> Notas: `[CIT: ...]` = referência a localizar. Inglês = língua-alvo. **No manuscrito
> final esta secção precede os Results** (ordem convencional Data → Methods → Results);
> mantida como ficheiro 04 só por ordem de redação. Tudo aqui descreve exatamente o que
> os scripts `psm_main_effect.R`, `selection_weights.py`, `psm_mediation.R` e
> `psm_robustness.R` implementam.

---

## 4.1 Estimand and assumptions

We work in the potential-outcomes framework [CIT: Rubin, 1974; Imbens & Rubin, 2015].
For candidate $i$ let $T_i \in \{0,1\}$ indicate above-median household income per
capita within the candidate's municipality, $Y_i$ the ENEM score, and $Y_i(1), Y_i(0)$
the potential scores under each treatment level. Our target is the average treatment
effect within each municipality,
$$\tau = \mathbb{E}\big[\,Y_i(1) - Y_i(0)\,\big],$$
estimated separately for the five sites rather than pooled, so that $\tau$ is
interpreted locally and its cross-site stability is an empirical finding rather than an
assumption (§2.2). Because treatment is a within-community median split of a continuous
variable, $\tau$ is the effect of moving from the lower to the upper half of the local
income distribution—of *relative* economic position—not of a marginal real or of any
specific income level.

Identification rests on three standard assumptions, which we state plainly because the
analysis is designed around their credibility. **(i) SUTVA:** one candidate's treatment
does not affect another's score, and "above-median income" denotes a single, common
condition. **(ii) Unconfoundedness:** $\{Y_i(1), Y_i(0)\} \perp T_i \mid X_i$, where
$X_i$ is the pre-treatment covariate vector of §4.2—conditional on observed
characteristics, treatment is as good as randomly assigned. This assumption is
untestable, and §4.6 is devoted to probing its failure. **(iii) Positivity:**
$0 < \Pr(T_i = 1 \mid X_i) < 1$, which the propensity and weighting diagnostics of
§4.3 assess via overlap and post-weighting balance.

## 4.2 Adjustment set and the role of parental education

The covariate vector $X_i$ comprises only genuinely **pre-treatment** characteristics:
age band, sex, self-declared race (five indicators), and parental education (a 0–5
schooling scale averaging the two parents). The treatment of parental education is the
methodological correction at the center of this study. Because a parent's schooling is
fixed long before a household's current income, it cannot be a downstream effect of
income; it is a pre-treatment **confounder** of the income–achievement relationship and
must be adjusted for. Conditioning on it as a *mediator*—as analyses that route the
income effect through parental schooling implicitly do—amounts to adjusting away part of
the very confounding the design must remove, biasing the total effect [CIT: confounder
vs. mediator; Rosenbaum, 1984; VanderWeele, 2015]. Conversely, variables plausibly
*downstream* of income—household material resources in particular—are excluded from
$X_i$ and reserved for the mediation analysis of §4.5; adjusting for a mediator when
estimating a total effect would likewise bias it.

## 4.3 Estimation of the causal effect

Our primary estimator is **augmented inverse-probability weighting (AIPW)**, a doubly
robust estimator that combines a model of treatment with a model of the outcome and is
consistent if *either* is correctly specified [CIT: Robins, Rotnitzky & Zhao, 1994;
Glynn & Quinn, 2010]. We implement it in two stages. First, we estimate the propensity
score $\hat{e}(X_i) = \Pr(T_i = 1 \mid X_i)$ by logistic regression and form ATE
weights ($1/\hat{e}$ for treated, $1/(1-\hat{e})$ for control) [CIT: WeightIt]. Second,
we fit a weighted outcome regression of $Y$ on treatment fully interacted with the
covariates, $Y \sim T \times X$, and recover the effect by g-computation—predicting each
unit's outcome under $T=1$ and $T=0$ and averaging the contrast [CIT: marginaleffects].
Fitting the outcome model under the propensity weights, with treatment–covariate
interactions, yields the doubly robust estimate: the weighting balances the covariate
distribution so that even a misspecified linear outcome model returns the correct ATE,
while the outcome model returns it if specified correctly regardless of the weights.
Standard errors are heteroskedasticity-robust (HC3), with the qualification noted in
§3.2.[^se]

As consistency checks we report two single-model estimators of the same estimand:
**propensity-score matching** (1:1 nearest-neighbor matching on $\hat{e}$ with
bias adjustment [CIT: Abadie & Imbens, 2006; Matching]) and **ordinary least squares**
($Y \sim T + X$). Agreement among AIPW, PSM, and OLS indicates robustness to
specification, distinct from robustness to unobserved confounding (§4.6). We assess
positivity and balance through covariate overlap and post-weighting standardized mean
differences, requiring $|\text{SMD}| < 0.1$ for every covariate (love plots,
`balance_*.png`).

## 4.4 Correction for exam-completion selection

The analytic sample contains only candidates present for all exam components, an
income-graded selection (§2.5) that is post-treatment and so cannot simply be ignored.
We model it explicitly [CIT: Hernán, Hernández-Díaz & Robins, 2004]. On the full
registrant population of the five municipalities—reconstructed from the raw microdata
without the presence filter—we fit a logistic model of completion on registration
covariates (income per capita, parental education, age band, household size, sex, and
race) and form **stabilized inverse-probability-of-completion weights**,
$\hat{w}^{\,sel}_i = \Pr(S=1) / \hat{\Pr}(S=1 \mid X_i)$. These reweight the analytic
sample toward the registrant population on observables. In the selection-corrected
estimates we multiply the treatment weights of §4.3 by $\hat{w}^{\,sel}$, stacking the
two weighting schemes; the effect on the estimates is small (§3.2).

## 4.5 Mediation: does income operate through material resources?

To ask *how* income raises scores, we decompose its total effect into an indirect path
through household material resources and a direct path through everything else, using
the causal-mediation framework of [CIT: Imai, Keele & Tingley, 2010]. The mediator is
`total_bens_residenciais`, a count of household durable goods—genuinely downstream of
current income and a direct proxy for the "purchasing-power" channel. We fit a mediator
model $M \sim T + X$ and an outcome model $Y \sim T + M + X$, with parental education
among the confounders $X$ in *both*, and estimate the average causal mediated effect
(ACME) and average direct effect (ADE) by nonparametric bootstrap (2,000 resamples,
percentile intervals). Identification additionally requires **sequential
ignorability**—no unobserved confounding of the mediator–outcome relationship given
$T$ and $X$ [CIT: Imai et al., 2010]—the analysis's strongest assumption, which we
stress-test with the mediation sensitivity parameter $\rho$ [CIT: Imai & Yamamoto,
2013].

## 4.6 Sensitivity to unobserved confounding

Because unconfoundedness (§4.1) is untestable, we quantify how far it can fail before
our conclusions do, using formal sensitivity analysis based on partial $R^2$ [CIT:
Cinelli & Hazlett, 2020]. For each site we report the **robustness value** $RV(q)$—the
strength, in partial $R^2$ with *both* treatment and outcome, that an unobserved
confounder must have to shift the estimate by a fraction $q$—and we **benchmark** that
strength against the strongest observed confounder, parental education, asking what a
confounder "$k$ times as strong" as parental education would do to the estimate. This
benchmarking is the analysis's honest core: it expresses an abstract threat in the
units of a covariate we can see (§3.4).

We adopt this approach in place of Rosenbaum bounds, which our design cannot support.
Rosenbaum's sensitivity test assumes *independent matched pairs*; obtaining them
requires matching without replacement, which in these data destroys covariate balance
(post-match $|\text{SMD}|$ up to 1.0), while the with-replacement matching that
preserves balance reuses control units across pairs and violates the independence the
test requires [CIT: Rosenbaum, 2002]. The two requirements cannot be met at once here.
The partial-$R^2$ approach operates directly on the outcome regression, needs no
matched pairs, and pairs naturally with our regression-based primary estimator.[^rb]

## 4.7 Software and reproducibility

Data preparation uses Python (DuckDB, pandas, scikit-learn); causal estimation uses R
(`WeightIt`, `marginaleffects`, `Matching`, `cobalt`, `mediation`, `sensemakr`). All
analyses fix `set.seed(123)` and are scripted end-to-end; code and derived datasets are
available at [CIT: repository / Supplementary]—a deliberate stance given the
reproducibility concerns motivating the study (§1).

---

[^se]: AIPW standard errors treat the estimated propensity weights as fixed and do not
propagate first-stage weight-estimation uncertainty; for a doubly robust estimator this
is defensible when the outcome model is well specified, and a two-stage bootstrap leaves
the conclusions unchanged [CHECK: confirmar bootstrap das 2 etapas]. *(Mesmo footnote
do §3.2 — consolidar num único local na versão final.)*

[^rb]: For completeness we still report Rosenbaum $\Gamma$ from a without-replacement
re-match in the Supplementary, flagging the balance failure that makes it
uninterpretable here; it is not part of the main analysis.
