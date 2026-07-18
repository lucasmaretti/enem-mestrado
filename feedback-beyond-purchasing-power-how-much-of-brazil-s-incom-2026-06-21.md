# Beyond purchasing power: how much of Brazil's income-achievement gap is causal, and what transmits it?

**Date**: 21/06/2026, 17:15:39
**Domain**: social_sciences/economics
**Taxonomy**: academic/research_paper
**Filter**: Active comments

---

## Overall Feedback

Treatment definition and policy inferences

Sections 2.3 and 3.1 define the treatment as current household income per capita above the municipality median, relying on data from the ENEM socioeconomic questionnaire. While the paper acknowledges that the estimand is relative position rather than a marginal real or a specific income level, the findings are subsequently used to establish conclusions about income transfers and cash as policy levers across the Highlights, the Abstract, Section 5.4, and Section 6. Because ENEM scores capture accumulated schooling, preparation, and home environments over many years, a median-split contrast in current relative income does not identify the dose-response effect of a targeted cash transfer. Furthermore, it does not distinguish an intervention on current income from a sustained socioeconomic rank across a student's life. The central policy inference ultimately stands apart from the specific treatment that is actually measured in the primary design.

Scope of the adjustment set

Sections 2.3 and 3.1 restrict confounding control to age band, sex, race, and parental education. This principled restriction avoids obvious post-treatment controls, but it leaves major structures outside the primary design, including family composition, school sorting, neighborhood context, prior achievement, and notably, household size. Household size functions uniquely in the current setup, as it enters both the treatment definition and the completion model, yet remains excluded from the causal adjustment set. Section 5.3 provides a narrative classification of omitted variables, but these classifications are not made operational through a causal diagram or rigorous alternative specifications. Relying on agreement among AIPW, PSM, and OLS methodologies alongside balance on a sparse observed set leaves readers interpreting the estimates in Table 3 as adjusted associations rather than compelling causal effects.

Specification of the AIPW estimator

Section 3.2 details a procedure involving a logistic propensity model, ATE weights, a propensity-weighted outcome regression with treatment-covariate interactions, and subsequent g-computation. While this functions as a form of weighted-standardization, it does not transparently constitute the canonical AIPW estimating equation unless the target equations are stated. The section makes broad claims about double robustness, asserting specifically that weighting will compel a misspecified linear outcome model to return the correct ATE. Verifying this claim requires transparency regarding the exact estimator, the augmentation and residual terms, the chosen nuisance-model specifications, overlap diagnostics, effective sample sizes, and any applied stabilization or trimming rules. Ambiguity regarding whether the featured estimator meets the rigorous requirements for the advertised double robustness complicates the presentation of the main causal evidence in Table 3.

Mediation and the non-material mechanism claim

Section 3.4 commits to a sensitivity analysis for the sequential ignorability assumption utilizing the mediation sensitivity parameter $\rho$, but Section 4.3 and Table 4 do not report this test. The broader issue rests on the chosen mediator: a contemporaneously measured count of durable goods. Although Section 4.3 identifies this proxy as coarse, the Abstract, Sections 5.1–5.2, and Section 6 translate the resulting average causal mediated effect (ACME) into a robust conclusion that the income-achievement gap is driven by largely non-material family advantage. Durable goods exclude clear material dimensions like private schooling, tutoring, transport, nutrition, study space, and exam preparation, and they conflate long-term family background with current purchasing power. The analytic framework supports the narrower finding that measured durable goods mediate little of the adjusted association, leaving a direct effect that is unmeasured, though not automatically non-material.

Integrating sensitivity results and the main effect

Table 5 demonstrates that confounding equivalent to parental education drives the adjusted effect to zero or negative in Jundiaí, Londrina, and Sobral, results in a borderline estimate in Caruaru, and clearly preserves the estimate only in Imperatriz. Given this documented fragility, headlining a stable causal effect of approximately $0.37$ standard deviations across the Abstract, Section 4.2, and Section 6 sets up a rhetorical hierarchy that separates the main causal finding from the paper's own stress-tests. A more accurate reflection of the findings is that the observed-covariate point estimate demonstrates consistency across sites while sitting heavily conditional upon assumptions about family-background confounding. Policy conclusions regarding cash transfers follow directly when framed as contingent upon this documented fragility, rather than positioned as following directly from the point estimates.

**Status**: [Pending]

---

## Detailed Comments (21)

### 1. Mediator timing in Section 4.3 needs support

**Status**: [Pending]

**Quote**:
> ### 4.3. Mechanism: income does not run through material resources

If income raised scores mainly by buying things-books, devices, a quiet roomthen a downstream measure of household material resources should absorb much of its effect. It does not. Decomposing the total effect through household assets via causal mediation analysis [10] leaves the effect overwhelmingly direct (Table 4, Figure 2): the average causal mediated effect (ACME) is small-2 to 7 points-and the mediated share ranges from $6 \%$ to $21 \%$, with a median near $11 \%$. The mediated proportion is largest in Caruaru $(21 \%)$ and smallest in the higher-income Southern and Southeastern sites (6-

**Feedback**:
The mediation interpretation relies on household assets being downstream of the above-median current-income treatment. The paper asserts this ordering, but durable-goods stocks may predate the income measure or be co-determined with longer-run socioeconomic status. Without stronger support for the temporal ordering, the ACME is difficult to interpret as the material-resources channel of the income effect rather than as a decomposition involving another dimension of socioeconomic background.

---

### 2. Missing results for mediation sensitivity analysis

**Status**: [Pending]

**Quote**:
> Identification additionally requires sequential ignorability-no unobserved confounding of the mediatoroutcome relationship given $T$ and $X$ [10]- the analysis's strongest assumption, which we stress-test with the mediation sensitivity parameter $\rho$ [18].

**Feedback**:
The promised mediation-sensitivity results for $\rho$ are not reported. Section 3.4 says the sequential-ignorability assumption for the mediation analysis is stress-tested with $\rho$, but Section 4.3 reports only ACME, ADE, total effects, and mediated proportions, while the later sensitivity section addresses the total effect rather than mediator-outcome confounding. This leaves an important robustness check missing for the claim that observable material resources mediate only a small share of the income effect.

---

### 3. Misclassification of material resources

**Status**: [Pending]

**Quote**:
> Taken together, these results recast the income-achievement gap. Most of it is compositional; the part plausibly caused by income is modest, does not run through the material resources income can buy, and cannot be cleanly separated from the family advantage income accompanies. The picture is consistent with a transmission that is non-material-the cultural capital, expectations, and home routines that income proxies but does not constitute [11, 12, 13]. The policy implication is pointed and, notably, robust to the analysis's own chief limitation: if part of the estimated effect is in fact unobserved family background, then income transfers would do even less. Cash alone is an inefficient instrument for closing the ENEM gap.

**Feedback**:
The mechanism and policy interpretation appears too strong because the durable-goods mediator does not cover purchased educational services or school type and quality, which the paper later treats as possible pathways left in the direct effect. The direct effect therefore should not be characterized as non-material solely from the mediation decomposition; that interpretation needs to rest on the combined sensitivity and family-background evidence rather than on excluding material pathways in general.

---

### 4. S2 balance table does not show AIPW diagnostics

**Status**: [Pending]

**Quote**:
> Table S2: Covariate balance for the matching consistency check

Table .8 reports the standardised mean differences (SMD) for all covariates before and after propensity-score matching, across the five municipalities. PSM serves as a consistency check on the primary AIPW estimator (Section 3); the AIPW weighting likewise brings every covariate below the $|\mathrm{SMD}|<0.1$ threshold. All post-matching

SMDs satisfy this criterion (maximum 0.097), the largest residual imbalance being on the age bracket in Sobral.

**Feedback**:
Supplementary Table S2 does not appear to display the AIPW/IPW balance diagnostics invoked in the main text. The table reports pre/post propensity-score matching SMDs, while the claim that the primary AIPW weighting brings every covariate below $|\mathrm{SMD}|<0.1$ is asserted but not numerically shown.

---

### 5. Inconsistent overall completion rates in Table 2

**Status**: [Pending]

**Quote**:
> Table 2: Exam-completion rate (\%) by within-municipality income quintile. Completion $=$ completed all components. The income gradient is itself steeper in the higher-income Southern and Southeastern cities ( +28 pp ) than in the Northeastern ones ( +14 pp ), where even bottom-quintile completion is comparatively high.

**Feedback**:
In Section 2.5, the 'Overall' completion rates reported in Table 2 are mathematically inconsistent with the quintile rates if the quintiles were constructed strictly within each municipality. If the bins divide a given municipality's population into five locally equal groups, the overall rate must match the arithmetic mean of the five quintiles. The observed discrepancies—where overall rates skew higher than the average in rich cities and lower in poor ones—strongly indicate the quintiles were calculated on a pooled, national basis rather than locally. This renders the 'within-municipality' label misleading, even though it does not invalidate the primary causal estimates computed locally.

---

### 6. Unclear selection-weight role in Table 3

**Status**: [Pending]

**Quote**:
> Table 3: Causal effect of above-median household income on ENEM score (points). AIPW standard errors are heteroskedasticity-robust (HC3). $\mathrm{SD}=\mathrm{AIPW}$ estimate divided by the within-city score standard deviation. Selection weight $=$ inverse-probability weight for exam completion (Section 2).
| Municipality | AIPW (primary) [95\% CI] | SD | PSM | OLS |
| :--- | :---: | ---: | ---: | ---: |
| Jundiáí (SP) | \$32.4[23.3,41.5]$ | 0.37 | 37.5 | 33.7 |

**Feedback**:
Table 3’s selection-weight note is ambiguous: the table labels the AIPW column as the primary estimate and includes no selection-weighted column, but the caption defines a completion-selection weight and the following paragraph says the correction moves estimates by at most about three points. This makes it unclear whether the displayed estimates are unweighted primary estimates, selection-corrected estimates, or only a subset of the estimators after selection correction.

---

### 7. Intro overstates what the mediation result identifies

**Status**: [Pending]

**Quote**:
> Taken together, these results recast the income-achievement gap. Most of it is compositional; the part plausibly caused by income is modest, does not run through the material resources income can buy, and cannot be cleanly separated from the family advantage income accompanies. The picture is consistent with a transmission that is non-material-the cultural capital, expectations, and home routines that income proxies but does not constitute [11, 12, 13]. The policy implication is pointed and, notably, robust to the analysis's own chief limitation: if part of the estimated effect is in fact unobserved family background, then income transfers would do even less. Cash alone is an inefficient instrument for closing the ENEM gap.

**Feedback**:
The introductory synthesis appears to overstate what the mediation result identifies. The analysis shows that observed household assets, measured by the durable-goods mediator, account for only a small share of the estimated effect; the remaining direct effect may still include unmeasured material or institutional pathways, including school-related resources. Thus the claim that the effect does not run through the material resources income can buy is stronger than the mediation design alone supports.

---

### 8. Section 4.4 sensitivity tied to OLS, not AIPW

**Status**: [Pending]

**Quote**:
> The fragility is therefore real and, in three of five sites, decisive.

Table 5: Sensitivity to unobserved confounding (outcome OLS). $R V(q=1)=$ strength a confounder needs (partial $R^{2}$ with treatment and outcome) to reduce the estimate to zero; $R V(q=1, \alpha=.05)=$ strength needed to render it statistically insignificant.
| Municipality | Estimate | $R V(q=1)$ | $R V(\alpha=.05)$ | Adjusted @ $1 \times$ par. educ. |
| :--- | ---: | ---: | ---: | :---: |
| Jundiái (SP) | 33.7 | $16.9 \%$ | $14.2 \%$ | $-2.1[-8.5,4.4]$ |

**Feedback**:
Table 5 analyzes outcome OLS, while the paper's primary causal estimates are AIPW. Since partial-$R^2$ robustness values are tied to the fitted regression and are not automatically inherited by AIPW, the text should make explicit that the table is an OLS-based sensitivity analysis or benchmark for the primary result, especially because Section 4.4 describes it as fragility of the surviving income effect.

---

### 9. Section 4.3 lower-bound claim for mediation

**Status**: [Pending]

**Quote**:
> One caveat deserves emphasis. Because the mediator is a single, coarse proxy-a count of durable goods-it measures the material channel with error, which mechanically attenuates the estimated mediated effect; the mediated proportions in Table 4 are therefore best read as a lower bound on the plausibly material channel, not a point estimate of it. The non-material reading does not, however, rest on this decomposition alone. The fragility to family-background confounding established next

**Feedback**:
The lower-bound interpretation of Table 4 is stronger than the mediation design warrants. A coarse durable-goods proxy may attenuate the measured channel under additional assumptions, but without assumptions about measurement error, omitted material pathways, and mediator-outcome confounding, the mediated proportions are identified only for the observed durable-goods mediator rather than as a one-sided bound on the broader material channel.

---

### 10. Abstract overstates what the mediation result shows

**Status**: [Pending]

**Quote**:
> Observable material resources, however, mediate only about a tenth of it (a fifth at most), leaving the effect overwhelmingly direct; and the estimate is sensitive to unobserved confounding no stronger than parental education. We argue the income-achievement gap is largely a signature of nonmaterial family advantage that income proxies but does not constitute. The findings caution against reading predictive importance as causal or policy importance, and imply that income transfers alone are an inefficient lever for closing achievement gaps in highly unequal settings.

**Feedback**:
The abstract’s move from small mediation through observable material resources to a largely nonmaterial-family-advantage interpretation appears stronger than the mediation evidence alone supports. The direct effect relative to a durable-goods mediator still includes unmeasured material channels, school access or quality, neighborhood pathways, and mediator measurement error. The body later acknowledges this caveat, but the abstract states the nonmaterial interpretation more definitively than the decomposition itself warrants.

---

### 11. Section 2.5 Table 2 overall rates look inconsistent

**Status**: [Pending]

**Quote**:
> Across our five municipalities the overall completion rate ranges from $69 \%$ to $74 \%$, but it climbs steeply within each city from
he bottom to the top income quintile-from roughly $53-69 \%$ in Q1 to $79-84 \%$ in Q5, a gradient of about +14 to +28 percentage points (Table 2). Because completion is post-treatment and correlated with income, simply discarding non-completers risks a

Table 2: Exam-completion rate (\%) by within-municipality income quintile. Completion = completed all components. The income gradient is itself steeper in the higher-income Southern and Southeastern cities ( +28 pp ) than in the Northeastern ones ( +14 pp ), where even bottom-quintile completion is comparatively high.
| Municipality | Q1 | Q2 | Q3 | Q4 | Q5 | Overall | Q5-Q1 |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Jundiaí (SP) | 55.8 | 58.0 | 65.2 | 74.1 | 83.5 | 74.1 | +27.7 |
| Londrina (PR) | 52.6 | 58.4 | 64.3 | 71.2 | 81.0 | 69.6 | +28.4 |
| Caruaru (PE) | 68.4 | 71.0 | 71.9 | 74.8 | 83.4 | 72.3 | +15.0 |

**Feedback**:
In Section 2.5, the reported 'Overall' completion rates in Table 2 are mathematically inconsistent with the quintile rates. If Q1–Q5 are truly within-municipality income quintiles (which formally partition the local population into five equal groups), the overall rate must equal the simple average of those five rates. However, the reported overall rates consistently diverge from the simple averages (e.g., Jundiaí's simple average is 67.3%, but the overall is 74.1%). This suggests a calculation error, a mismatch in denominators, or that the quintiles were actually calculated on a pooled rather than local basis.

---

### 12. Questionable temporal ordering of the durable goods mediator

**Status**: [Pending]

**Quote**:
> The mediator is a count of household durable goods-genuinely downstream of current income and a direct proxy for the "purchasing-power" channel. We fit a mediator model $M \sim T+X$ and an outcome model $Y \sim T+M+X$, with parental education among the confounders $X$ in both, and estimate the average causal mediated effect (ACME) and average direct effect (ADE) by nonparametric bootstrap

**Feedback**:
In Section 3.4, the theoretical claim that household durable goods are 'genuinely downstream' of current income is potentially vulnerable in cross-sectional survey data. Durable goods are stock variables accumulated over time, while current income is a flow. It is highly likely that substantial portions of current durable goods were purchased with past income, meaning the goods may partially act as a proxy for an unobserved pre-treatment confounder (permanent household wealth) rather than operating purely as a post-treatment mediator. While this interpretation does not inherently overturn your broader finding—since controlling for these goods mediates very little of the total effect, shifting the focus to non-material avenues—the strict temporal and causal ordering assumption is theoretically questionable and warrants clarification.

---

### 13. Figure 1B plots OLS estimates instead of primary AIPW estimates

**Status**: [Pending]

**Quote**:
> ![](/documents/eb7746cb-6561-4fb5-88c5-a784d185b269/images/image_001.jpg)
Figure 1: Predictive dominance versus causal modesty. (A) Household income per capita is the strongest predictor of ENEM performance in a gradient-boosted model (XGBoost gain; Supplementary Table .6). (B) The same variable's causal footprint is modest: the raw within-municipality gap between above- and below-median households ( $0.60-0.72 \mathrm{SD}$ ) roughly halves after adjustment for pre-treatment confounders, to a consistent $\approx 0.37 \mathrm{SD}$ across five heterogeneous municipalities.

**Feedback**:
Figure 1B appears to plot the OLS standardized estimates from Table 3 rather than the primary AIPW estimates discussed in the text and caption. The figure labels the adjusted mean as about $0.38$ SD, and the individual red points appear to align with OLS values such as Londrina’s $36.2/91.2 \approx 0.40$ rather than the AIPW pattern. This creates uncertainty about which adjusted causal estimates the visual is presenting.

---

### 14. Section 4.4 ability argument shifts from association to causation

**Status**: [Pending]

**Quote**:
> The ability objection, formally. The confounder most often raised against incomeachievement estimates is innate ability. Sensitivity here is governed by a confounder's association with both treatment and outcome, and ability is asymmetric on these two margins: it plausibly explains a substantial share of score variation, but very little of whether a household sits above or below its community's income median-a teenager's
ability does not determine the family's economic position. Its confounding strength is thus bounded well below that of parental education, which predicts both a household's income and a child's achievement.

**Feedback**:
The treatment-side claim about innate ability is stated too strongly. Sensitivity depends on residual association with treatment as well as outcome; the fact that a teenager's ability does not directly determine family income does not by itself rule out association through inherited parental traits or broader family endowments. The conclusion that ability's confounding strength is bounded below parental education should therefore be framed as an assumption or supported by evidence.

---

### 15. Flawed causal reasoning regarding innate ability

**Status**: [Pending]

**Quote**:
> The confounder most often raised against incomeachievement estimates is innate ability. Sensitivity here is governed by a confounder's association with both treatment and outcome, and ability is asymmetric on these two margins: it plausibly explains a substantial share of score variation, but very little of whether a household sits above or below its community's income median

**Feedback**:
The innate-ability discussion is somewhat too categorical. If child ability is being used as shorthand for inherited or family-level endowments, it could still be associated with household income even without a direct causal effect from the teenager to family income. The paper should distinguish child-level ability from broader family background more explicitly before concluding that ability is weaker than parental education as a confounder.

---

### 16. Unexplained shift to OLS estimates for mediation analysis in Table 4

**Status**: [Pending]

**Quote**:
> Decomposing the total effect through household assets via causal mediation analysis [10] leaves the effect overwhelmingly direct (Table 4, Figure 2): the average causal mediated effect (ACME) is small-2 to 7 points-and the mediated share ranges from $6 \%$ to $21 \%$, with a median near $11 \%$.

**Feedback**:
The mediation section appears to decompose the OLS total effect rather than the primary AIPW estimate: the “Total” values in Table 4 match the OLS column in Table 3, not the AIPW column. Because Section 4.2 identifies AIPW as the primary estimator, the text should make clear that the mediation decomposition is model-based/OLS rather than a decomposition of the primary AIPW estimates.

---

### 17. Section 5.3 school quality classification is too categorical

**Status**: [Pending]

**Quote**:
> - School quality and type-plausibly a mediator, not a confounder. If higher income buys access to better schooling that in turn raises scores, school quality is on the pathway; its omission does not bias the total effect we estimate, and it is one reason the direct effect is large. We do not adjust for it precisely so as not to block this channel.
- Neighbourhood-confounder, moderate. A common cause via local amenities and peers, partly absorbed by the within-municipality design but not fully.

**Feedback**:
The school quality/type classification may be too one-sided. Schooling can be a pathway if income buys access, but relative to a contemporaneous above-median income measure it may also reflect prior socioeconomic background, neighborhood sorting, or family preferences that are associated with both income and achievement. The causal status is therefore ambiguous, so the claim that omitting school quality/type cannot bias the total effect depends on a stronger ordering than is shown here.

---

### 18. PSM replacement status is unclear across S2 and S3

**Status**: [Pending]

**Quote**:
> ## S3: Rosenbaum bounds and why they are not used as primary

For completeness we note the fate of Rosenbaum sensitivity bounds, the more familiar tool in this literature. Their signed-rank test assumes independent matched pairs, which requires matching without replacement. In these data, without-replacement matching destroys covariate balance, with post-match |SMD| reaching up to 1.0 -an order of magnitude above the 0.1 threshold-so the resulting $\Gamma$ values are computed on an unbalanced design and are not interpretable. With-replacement matching restores balance but reuses control units across pairs, violating the pair-independence the test requires.

**Feedback**:
The PSM matching design is under-specified. S3 makes replacement status central to the Rosenbaum-bounds argument, but the methods description and Table S2 note do not state whether the reported PSM estimates and balance diagnostics used matching with replacement. This makes it harder to connect the balanced PSM results in Table S2 with the claim that Rosenbaum bounds are not interpretable for this design.

---

### 19. Flawed causal reasoning regarding innate ability

**Status**: [Pending]

**Quote**:
> The most-cited candidate, innate ability, is partly defused-it predicts scores but bears weakly on household income-yet broader family background does not enjoy that reprieve.

**Feedback**:
The treatment of innate ability may be too quick. Even if a teenager's ability does not causally determine household income, inherited ability or parental cognitive skills could still induce an association between household income and the child's ability. The claim that ability bears weakly on income is safest if ability means residual child-specific ability after parental education and broader family background, rather than familial cognitive endowment more generally.

---

### 20. Section 2.2 overstates what municipality fixes

**Status**: [Pending]

**Quote**:
> The economic meaning of a given household income is local: the same nominal income buys different living standards, faces different labour markets, and sits in different supplies of schooling across Brazil's municipalities. Pooling candidates nationally and splitting them at a single income threshold would therefore conflate region with in-come-a poor household in São Paulo and a comfortable one in Maranhão could fall on the same side of a national cut. We avoid this by working within municipalities: in each site we define economic advantage relative to that municipality's own income distribution, holding the local cost of living, labour market, and school supply fixed by construction.

**Feedback**:
The within-municipality design fixes the municipal school market only in a broad between-site sense. It does not, by itself, hold individual access to school type, school quality, neighborhoods, or other within-city educational opportunities fixed. Since the paper later treats school quality and type as possible pathways, the phrase school supply fixed by construction seems to overstate the design-based control provided by the municipality comparison.

---

### 21. Section 3.3 selection weights use ambiguous X

**Status**: [Pending]

**Quote**:
> The analytic sample contains only candidates present for all exam components, an income-graded selection (Section 2) that is post-treatment and so cannot simply be ignored [17]. On the full registrant population of the five municipalities-reconstructed from the raw microdata without the presence filter-we fit a logistic model of completion on registration covariates (income per capita, parental education, age band, household size, sex, and race) and form stabilised inverse-probability-of-completion weights, $\hat{w}_{i}^{\text {sel }}=\operatorname{Pr}(S=1) / \hat{\operatorname{Pr}}\left(S=1 \mid X_{i}\right)$. These reweight the analytic sample toward the registrant population on observables. In the selection-corrected estimates we multiply the treatment weights above by $\hat{w}^{\text {sel }}$, stacking the two weighting schemes.

**Feedback**:
In Section 3.3, there is a notational ambiguity in the selection-weight formula. The denominator is written conditioning on $X_i$, which was rigorously defined earlier (Sections 2.3 and 3.1) as the pre-treatment adjustment vector excluding income. However, the text immediately preceding the formula states that the fitted completion model includes income per capita. Reusing $X_i$ for this broader set obscures whether the selection model mathematically conditions on the continuous income measure or strictly retains the original confounder set. Using distinct notation (e.g., adding $T_i$ or income to the conditioning set explicitly) would clarify the exact specification executed.

---
