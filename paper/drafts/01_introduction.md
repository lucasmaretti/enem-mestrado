# 1. Introduction (DRAFT v1)

> Notas: `[CIT: ...]` = referência a localizar/confirmar (não inventar). Números
> verificados na re-análise. Inglês = língua-alvo do paper.

---

Brazil's *Exame Nacional do Ensino Médio* (ENEM) is the principal gateway to public
higher education, mediating access to tuition-free federal universities and to
income-contingent aid at private ones [CIT: ENEM as gateway / SISU-ProUni]. Like
most measures of academic achievement, ENEM performance is steeply stratified by
socioeconomic status: across the income distribution, average scores rise
monotonically, and the gap between the poorest and richest brackets exceeds 160
points—well over a standard deviation [CIT: descriptive ENEM inequality; our
descriptive analysis]. Few empirical regularities in Brazilian education are as
robust, or as readily invoked to justify redistributive policy, as the association
between family income and exam performance.

That association is also exactly what predictive models recover. In administrative
microdata and in machine-learning pipelines—including our own—family income emerges
as the single strongest individual-level predictor of ENEM performance, ahead of
parental education, school type, and race [CIT: predictive literature; Supplementary
Table S1]. The temptation is to read this predictive dominance as a policy mandate:
if income is what most distinguishes high from low scorers, then transferring income
should most efficiently raise scores. This inference is so intuitive that it is
rarely stated, let alone tested.

Yet predictive importance and causal importance answer different questions, and a
policy lever requires the latter. A variable can top a predictive model because it
*proxies* a web of advantages without itself *producing* the outcome; conditioning
on it improves prediction whether or not intervening on it would change anything.
The distinction is the substance of Pearl's ladder of causation, which separates
association (rung one) from intervention (rung two) [CIT: Pearl, 2009]. The
policy-relevant claim—"raising income raises scores"—lives on the second rung, and
nothing about a variable's predictive rank guarantees that it survives the climb.
The central question of this paper is therefore not *whether* income predicts ENEM
performance, but *how much* of the association is causal, *through what channels* it
operates, and *how robust* that causal interpretation is to the confounders an
observational design cannot rule out.

Answering the rung-two question from observational data, however, demands an
assumption that no quantity of data can verify. Identifying a causal effect by
covariate adjustment presumes *unconfoundedness*—that the variables we condition on
capture every common cause of income and achievement—and in a domain shaped by
ability, expectations, and family background, that presumption is rarely fully
credible and never directly testable [CIT: ignorability / unconfoundedness; Imbens &
Rubin, 2015]. We therefore decline to rest our conclusions on it. Alongside each
point estimate we report a formal sensitivity analysis that asks not *whether*
unobserved confounding is present, but *how strong* it would have to be to overturn
the result, benchmarked against the strength of the confounders we do observe [CIT:
Cinelli & Hazlett, 2020]. The stance is deliberate, because the judgment that
ultimately licenses a causal claim is substantive rather than statistical. As Cinelli
remarks, "statistics itself cannot answer this question for us—expert knowledge needs
to come in; our job as statisticians is to help elicit the proper expert knowledge to
make this judgement" [CIT: Cinelli, palestra—confirmar registo citável; cf. Cinelli &
Hazlett, 2020]. Our aim is to lay the evidence out so that such judgment can be
brought to bear, with the fragility of the causal claim made explicit rather than
hidden.

That this question can be posed empirically at all owes much to INEP's release of the
ENEM microdata, an unusually rich public evidence base for studying Brazilian
education—the kind of resource that lets schooling networks, researchers, and
managers ground policy in evidence rather than assumption [CIT: Lemann Foundation;
INEP microdata]. That base is, however, becoming harder to use: a recent assessment
finds that tightening restrictions on educational microdata discourage researchers,
compromise the reproducibility of published findings, and erode the data-science
training that had relied on INEP's files [CIT: OK Brasil, 2026, *Microdados
Educacionais — Sumário Executivo*]. The conjunction is exactly the one to worry
about—a high-stakes policy domain studied, increasingly, with incomplete data and
without the causal tools the questions require, where a confidently mismeasured
effect can misdirect scarce resources. We take that concern as motivation rather than
subject: what follows is a fully reproducible causal analysis of an open—if newly
constrained—dataset, on a question where the distance between predictive and causal
evidence carries direct weight for policy.

We address these questions with ENEM 2023 microdata for five municipalities chosen
to span Brazil's regional and income range, from Imperatriz (Maranhão) to Jundiaí
(São Paulo). Within each municipality we define treatment as household income per
capita above the local median and estimate its effect on ENEM scores using
propensity-score matching and, as our primary estimator, augmented inverse-
probability weighting (AIPW), which yields doubly robust point estimates with valid
standard errors [CIT: Glynn & Quinn, 2010; Abadie & Imbens, 2006]. Because the
analytic sample is restricted to candidates who completed all exam components—a
post-treatment, income-graded selection—we model exam completion and reweight to
probe whether attrition distorts the estimates. We then ask *how* income operates,
decomposing its effect through a downstream mediator (household material resources)
via causal mediation analysis [CIT: Imai, Keele & Tingley, 2010]. Crucially, and
unlike treatments of these data that condition on parental education as if it were a
channel, we treat parental education as a pre-treatment *confounder*: a parent's
schooling is fixed long before a household's current income and cannot be an effect
of it. Finally, we quantify the claim's fragility with the formal sensitivity
analysis introduced above.

Climbing the ladder deflates the naive reading at every step. The within-municipality
gap between students above and below the local median income is 56–72 points; after
adjustment, roughly half survives—a consistent causal estimate of about 35 points,
or ~0.37 of a standard deviation, stable across all five municipalities and robust
to completion selection (reweighting moves it by about two to three points). The mechanism,
however, is not what a material reading would predict: observable household
resources mediate only about a tenth of the effect, leaving it overwhelmingly
*direct*—that is, operating through channels we do not observe. And the surviving
estimate is fragile: an unobserved confounder no stronger than parental education
would be sufficient to erase it in most of the five municipalities. The most-cited
candidate, innate ability, is
partly defused—it predicts scores but bears weakly on *household* income—yet broader
family background does not enjoy that reprieve.

Taken together, these results recast the income–achievement gap. Most of it is
compositional; the part plausibly caused by income is modest, does not run through
the material resources income can buy, and cannot be cleanly separated from the
family advantage income accompanies. The picture is consistent with a transmission
that is *non-material*—the cultural capital, expectations, and home routines that
income proxies but does not constitute [CIT: Bourdieu, 1986; Lareau, 2003; Coleman,
1966]. The policy implication is pointed and, notably, robust to the analysis's own
chief limitation: if part of the estimated effect is in fact unobserved family
background, then income transfers would do *even less*. Cash alone is an inefficient
instrument for closing the ENEM gap.

This paper makes three contributions. First, it provides causal estimates of the
effect of relative income on ENEM performance that are consistent across diverse
contexts and robust to estimator choice and to differential exam completion.
Second, it shows that the effect is largely *not* transmitted through observable
material resources, locating the mechanism in unobserved, plausibly non-material
channels. Third, it bounds the causal claim honestly, demonstrating its sensitivity
to family-background confounding. More broadly, the study is a cautionary case
against reading predictive importance—increasingly drawn from machine-learning
models—as causal or policy importance in educational inequality research. The
remainder of the paper proceeds as follows. [ROADMAP — preencher após estrutura final.]
