# Income, parental education and school performance in Brazil: causal evidence from five municipalities

**Date**: 05/03/2026, 11:55:29
**Domain**: social_sciences/economics
**Taxonomy**: academic/research_paper
**Filter**: Active comments

---

## Overall Feedback

Here are some overall reactions to the document.

**The temporal ordering in the mediation graph**

The analytical framework models the causal pathway as income $\rightarrow$ parental education $\rightarrow$ ENEM (Abstract; Sections 2.3.2, 3.3–3.4; Table 4). A structural challenge here is the temporal ordering of these variables. Parental educational attainment is fixed long before current household income is measured at the time of ENEM registration. Estimating the "effect of above-median income on parental educational attainment" (Table 4) posits an intervention on current income that retroactively alters parental education.

Because parental education canonically operates as a pre-treatment determinant of household income rather than a downstream effect of it, the Average Causal Mediation Effect (ACME) and Average Direct Effect (ADE) decomposition as currently specified does not map to a plausible real-world intervention. Correspondingly, excluding parental education in Model B removes a pre-treatment confounder, which introduces omitted-variable bias rather than capturing the "total observed income effect to flow through all channels" (Section 3.2; Figure 1). Re-specifying the causal graph—perhaps by treating parental education strictly as a confounder, reversing the mediation direction, or selecting a genuinely downstream mediator—will align the paper's estimands with its analytical claims.


**Identifying the municipal reform effect**

The manuscript's core interpretive move attributes Sobral's higher mediated proportion to the success of municipal reforms, concluding that a "school-quality equalisation policy has substantially decreased the material component of income advantage" (Abstract; Sections 3.4 and 4.3). Measuring such an effect requires isolating the reform's impact from other local factors. The current design relies on a cross-sectional comparison across five purposively selected municipalities (Section 2.2.2) without a reform counterfactual, pre-period data, or within-city variation in reform exposure.

Without these complementary identification strategies, the data cannot separate the specific effect of the reform from broader compositional differences or differing confounding structures across the cities. Furthermore, equating the ADE with "material inputs" strains the formal definition of the estimand; the ADE strictly captures all causal pathways not flowing through the specified mediator. The observation that the ADE is nearly identical in Sobral and Imperatriz (Table 3; Section 3.4) adds complexity, as it does not inherently demonstrate that Sobral's reforms attenuated the non-parental-education channel.


**The comparative interpretation of the treatment estimand**

The treatment assignment relies on a localized definition, categorizing candidates as treated if they fall above the median income within their specific municipality (Section 2.2.3). The manuscript interprets the resulting $34-40$ point causal estimates as evidence of a "general structural relationship" across contexts "spanning a four-fold income range" (Abstract; Section 3.2; Section 4.1; Conclusions). 

Because the treatment corresponds to entirely different absolute income ranges in each city, uniform Average Treatment Effects can arise mechanically from comparing the upper and lower halves of any local distribution. This analytical pattern does not confirm that a specific, transportable income intervention produces invariant effects across diverse municipalities. To sustain the narrative regarding cross-city invariance, the analysis requires a comparable absolute treatment anchor—such as national income cutpoints or continuous dose-response analysis—or the claims must be recalibrated to explicitly reflect the local relative-income contrast actually identified in the data.


**Sample attrition and selection into completion**

The analysis restricts the sample to candidates who completed all exam components, dropping approximately $46\%$ of registrants (Section 2.2.1). The text explicitly acknowledges that these non-completers are "disproportionately low-income and low-performing" (Section 4.4). Conditioning on a post-treatment variable so heavily influenced by socioeconomic status shifts the estimand away from the general student or registrant population toward "effects among exam completers," while concurrently introducing selection and collider bias into the analytical sample.

This selection problem is highly consequential for the comparative claims regarding Sobral and Imperatriz. If municipality-specific completion patterns vary structurally by income, differential attrition could distort both the propensity score matching estimates and the mediation proportions, manufacturing cross-city differences that do not derive from underlying learning processes. Providing robust city-by-income completion diagnostics and incorporating a formal sensitivity or correction strategy—such as inverse-probability weights or formal bounds—will establish that the deviant case findings are not artifacts of differential sample filtering.

**Status**: [Pending]

---

## Detailed Comments (4)

### 1. Contradictory role of parental education

**Status**: [Pending]

**Quote**:
> they must be pre-treatment variables that predict both treatment assignment (income level) and the outcome (ENEM score), without being affected by the treatment themselves. We include: (i) race/ethnicity (cor_raca; reference category: white); (ii) parental educational attainment (nivel_educacional_pais; ordinal 0-5 scale constructed from the maximum education level of either parent); (iii) age bracket (faixa_etaria); (iv) sex; and (v) household size (qtd_pessoas). Parental educational attainment serves a dual role: as a matching covariate in the main specification (Model A) and as the focal mediator in the decomposition analysis.

**Feedback**:
The treatment/mediator ordering needs to be reconciled. In the covariate section you state matching covariates “must be pre-treatment variables … without being affected by the treatment,” yet in the same paragraph parental educational attainment is designated as the focal mediator for the Imai–Keele–Tingley causal mediation analysis. Under that mediation framework, the ACME is defined for a post-treatment mediator that is (at least in principle) causally affected by treatment. Substantively, parental education typically temporally precedes (and plausibly causes) current household income, so it reads more naturally as a pre-treatment confounder than as a mediator of income’s effect on ENEM scores. As written, this creates a conceptual conflict that affects the causal interpretation of the mediation decomposition.

---

### 2. Invalid standard errors for propensity score matching

**Status**: [Pending]

**Quote**:
> Matching is one-to-one on the linear propensity score (logit scale) with bias-adjusted estimates and Abadie-Imbens standard errors [3], implemented via the Matching package in R [12].

**Feedback**:
The description of uncertainty quantification for propensity-score matching would benefit from clarification. You state that you match one-to-one on the (estimated) linear propensity score and report Abadie–Imbens standard errors as implemented in the R Matching package. Some Abadie–Imbens variance results are derived for matching on covariates treated as fixed, and matching on an estimated propensity score can require accounting for the first-stage estimation step to obtain the correct asymptotic variance. As written, it is unclear whether the reported confidence intervals are using an estimator appropriate for matching on an estimated propensity score, or an approximation that ignores first-stage uncertainty.

---

### 3. Invalid use of Wilcoxon signed-rank test for matching with replacement

**Status**: [Pending]

**Quote**:
> First, to assess robustness of the matching estimates to unmeasured confounding of the treatment-outcome relationship, we compute Rosenbaum bounds [14] via the Wilcoxon signed-rank statistic using psens() from the rbounds package.

**Feedback**:
There is a potential mismatch between matching “with replacement” and the Wilcoxon signed-rank–based Rosenbaum bounds implemented by `rbounds::psens()`. If controls are reused across multiple treated observations, the resulting matched-pair outcome differences are not independent, whereas Wilcoxon-based sensitivity calculations are typically derived for independent matched pairs/sets. It would help to clarify the matched structure supplied to `psens()` (e.g., whether the bounds were computed on a pairing without duplicate controls, or whether dependence from replacement is negligible in practice) and how this affects interpretation of the reported $\Gamma$ values.

---

### 4. Incorrect claim that the ADE estimate does not depend on SI-2

**Status**: [Pending]

**Quote**:
> First, the direction of potential bias is known: unobserved parental ability-the most plausible SI-2 confounder-would inflate the ACME (upward bias) rather than create it, since it predicts both higher parental education and higher child performance. Accordingly, the ADE estimate, which does not depend on SI-2, is conservative and robust.

**Feedback**:
The sentence “the ADE estimate, which does not depend on SI-2” is methodologically inaccurate in the Imai–Keele–Tingley potential-outcomes mediation framework used here: point identification of both ACME and ADE generally relies on mediator ignorability (SI-2), not only the total effect. The directional-bias intuition seems reasonable (e.g., if unobserved parental ability inflates ACME, the implied ADE from the decomposition would be biased downward), but the text should distinguish this “conservative lower-bound” argument from a claim that ADE is independent of SI-2.

---
