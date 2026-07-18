# Beyond purchasing power: how much of Brazil's income-achievement gap is causal, and what transmits it?

**Date**: 03/07/2026, 10:21:53
**Domain**: social_sciences/economics
**Taxonomy**: academic/research_paper
**Filter**: Active comments

---

## Overall Feedback

**Mapping the relative estimand to policy conclusions**

The Abstract, Highlights, Section 5.4, and the Conclusion repeatedly suggest that income or cash transfers alone serve as a weak lever for closing the achievement gap. While Sections 2.3, 3.1, 5.4, and the limitations carefully note that the treatment is above-median household income per capita within a municipality—rather than a specific cash-transfer dose-response—the broader policy inferences rely on assumptions that extend beyond this setup. Concluding that cash transfers are an unlikely lever requires assumptions about transfer size, timing, duration, and whether a proposed policy would move households across the observed relative-position contrast. Furthermore, an adjusted effect of roughly $0.33$–$0.39 \mathrm{SD}$ is not self-evidently small in education policy terms in the absence of a policy-relevant simulation or cost scale. The document should consider introducing a continuous or bracketed income analysis tied to plausible transfer shifts, or alternatively, constrain the concluding claims to the rigorously supported point that predictive dominance does not validate income as the premier achievement lever.

**Exposure definition and the time index**

Although Sections 2.3 and 3.1 define treatment based on current household income per capita, ENEM scores are the culmination of years of schooling, family investments, and grade progression. The current design treats age, sex, race, and parental education as pre-treatment covariates, while excluding assets and school variables as downstream. However, factors such as age/grade delay, durable goods, and school type may actually follow from previous income levels or a broader socioeconomic trajectory, raising questions about whether they are consequences of current income. This leaves the core estimand sliding between a current-income intervention, a sustained income trajectory, and a measure of relative socioeconomic position. Integrating a time-indexed causal diagram would discipline the classification of covariates, mediators, and mixed pathways, and clarify exactly which exposure is under investigation.

**Alignment of the sensitivity analysis with the primary estimator**

The headline claim regarding the fragility of the findings is rooted in a partial-$R^{2}$ sensitivity analysis conducted on the unweighted OLS benchmark in Table 5, despite the primary causal estimates relying on an AIPW estimator. Section 4.4 acknowledges this divergence. The point-estimate similarity between OLS and AIPW does not formally guarantee that the weighted or overlap-restricted estimand would be overturned by the same unobserved-confounding strength. This structural divergence is particularly relevant given Supplementary Table .10, which reveals residual parental-education imbalance under the primary GLM weights in Jundiaí and Londrina, with max SMDs of $0.459$ and $0.216$ and a treated ESS of only $384$ in Jundiaí. The text should either extend the sensitivity analysis to a weighted/AIPW or overlap-population analogue, or sharply define Table 5 as an OLS-benchmark sensitivity analysis rather than the definitive fragility result for the primary estimate.

**Target population and test completion**

Sections 2.5 and 3.3 adeptly note that exam completion is post-treatment and income-graded, taking the necessary step to reweight complete-test-takers toward the registrant population on observables. A core challenge remains for non-completers: their ENEM score is missing and conceptually undefined, meaning the inverse-probability-of-completion weighting recovers a score-if-completed or missing-at-random estimand, which rests on strong assumptions concerning selection on modeled covariates. Exam completion is arguably part of the broader socioeconomic pathway driving educational opportunity, rather than pure attrition. Distinguishing mathematically and conceptually between the complete-test-taker ATE, a registrant-population score-if-completed ATE, and any broader estimand that encompasses test participation itself will align the claims with the weighting methodology.

**Interpreting the direct effect and the durable-goods mediator**

The mediation decomposition in Sections 3.4 and 4.3 runs through an unweighted OLS framework using a count of household durable goods, while the primary total-effect estimator is AIPW. Because durable goods represent a contemporaneous stock substantially accumulated from past income, they likely proxy long-run wealth as much as they reflect the downstream purchasing power of current income. Moreover, the average causal mediated effect (ACME) falls to zero under residual mediator-outcome correlations as small as $0.05$–$0.10$. While the text notes the direct effect could house unmeasured material pathways, the Highlights, Section 4.3 title, Section 5.1, and Section 5.2 heavily favor interpreting the direct effect as non-material family advantage. Because school type is utilized in the predictive analysis and highlighted in Section 5.3 as both a mediator and confounding conduit, maintaining it as an unmeasured factor keeps a major purchased educational input entirely inside the black box. Reframing the mechanism conclusion as a narrow finding regarding measured durable goods, or executing secondary mediation checks involving school-sector restrictions if data permit, builds a deeper investigation of this mechanism.

**Status**: [Pending]

---

## Detailed Comments (22)

### 1. Conflation of direct effect mechanisms with confounding bias

**Status**: [Pending]

**Quote**:
> Its credible occupants are of two kinds. One is material but unmeasured: private schooling, tutoring and preparatory courses, transport, nutrition, a dedicated study space-educational inputs bought with income that no asset inventory records. The other is the non-material transmission long emphasised in the sociology of education: the cultural capital, linguistic repertoire, academic expectations, and home routines through which advantaged families convert
standing into achievement [11, 12, 13]. The mediation decomposition alone cannot separate the two. What tilts our reading toward the second is the conjunction with the sensitivity analysis: the effect is fragile to exactly the family-background confounding that non-material advantage implies, and that fragility is estimated without reference to the mediator. On this reading income is substantially a marker of these resources rather than their source-correlated with them because the same family background produces both

**Feedback**:
Section 5.2 risks mixing two meanings of the direct effect. Unmeasured inputs caused by income can be part of the true direct effect relative to the measured assets mediator, but cultural capital described as arising from the same family background that also produces income is a source of confounding bias, not a causal channel from income. The discussion should more clearly separate unmeasured mediators from omitted family-background confounding absorbed by the estimated direct effect.

---

### 2. Mischaracterization of effect size magnitude

**Status**: [Pending]

**Quote**:
> The policy reading survives the analysis's own fragility: whether the adjusted effect is causal or partly reflects family background, income transfers alone are an unlikely lever for closing achievement gaps in highly unequal settings.

**Feedback**:
The Abstract’s policy conclusion is too strong under the fully causal reading. If the adjusted effect of about $0.37$ SD were genuinely causal, it would be educationally meaningful even if it did not close the whole gap; the argument that cash transfers alone are a weak lever depends on additional assumptions about scale, cost, timing, and the distinction between the paper’s relative-income estimand and the dose-response effect of an actual transfer.

---

### 3. Endogenous treatment threshold based on analytic sample

**Status**: [Pending]

**Quote**:
> Within each municipality, treated and control groups are of comparable size (the per-capita-income median splits each city into near-halves), totalling between 3,757 and 6,383 candidates. The final column reports the raw within-municipality gap: the unadjusted mean-score difference between aboveand below-median candidates, which ranges from 56 to 72 points

**Feedback**:
The definition of the local income median is ambiguous. Table 1’s near-half splits among complete test-takers could be read as implying that the median was computed after applying the exam-completion restriction. If so, the selection-corrected analysis would estimate effects relative to the completer income distribution rather than the stated registrant/community income distribution, which would change the estimand. The paper should clarify whether the median threshold is computed before or after restricting to complete test-takers and align the selection correction with that choice.

---

### 4. Section 2.5: selection reweighting needs its estimand

**Status**: [Pending]

**Quote**:
> Because completion is post-treatment and correlated with income, simply discarding non-completers risks a form of selection bias: the analytic sample is a non-random, income-related subset of the population the estimand concerns.

Table 2: Exam-completion rate (\%) by within-municipality income quintile. Completion $=$ completed all components. Quintiles are computed within each municipality, on registrants with valid income data (ties broken by rank order), so each city's overall rate equals the mean of its five quintile rates by construction. The income gradient is itself steeper in the higher-income Southern and Southeastern cities ( +27 to +28 pp ) than in the Northeastern ones ( +11 to +14 pp ), where even bottom-quintile completion is comparatively high ( $65-67 \%$ versus $56-59 \%$ ).
| Municipality | Q1 | Q2 | Q3 | Q4 | Q5 | Overall | Q5-Q1 |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Jundiaí (SP) | 59.4 | 67.3 | 75.3 | 81.2 | 87.1 | 74.1 | +27.7 |
| Londrina (PR) | 56.0 | 63.9 | 70.0 | 75.6 | 82.6 | 69.6 | +26.6 |
| Caruaru (PE) | 67.2 | 70.9 | 72.6 | 71.4 | 79.2 | 72.3 | +12.0 |
| Sobral (CE) | 66.7 | 71.3 | 70.1 | 75.0 | 80.9 | 72.8 | +14.2 |
| Imperatriz (MA) | 64.6 | 66.7 | 66.9 | 69.1 | 75.5 | 68.6 | +10.9 |


We address this directly rather than assume it away. We model the probability of completion as a function of observed characteristics and reweight the analytic sample by the inverse of that probability, so that the weighted sample reconstructs the registrant population on observables; the construction is detailed in Section 3 and its (small) effect on the estimates reported in Section 4.

**Feedback**:
The completion-weighted analysis needs an explicit selection estimand and missing-outcome assumption. Reweighting complete cases can reconstruct the registrant population on observed covariates, but it identifies an ENEM-score effect for all registrants only if completion is conditionally independent of the relevant potential outcomes given the variables in the completion model, with adequate positivity.

---

### 5. 5.4 cash-transfer inference exceeds the estimand

**Status**: [Pending]

**Quote**:
> The policy inference the predictive evidence suggests-that transferring income is an efficient way to raise scores-does not survive the climb. Before stating the conclusion, its scope: our estimand is relative economic position within a municipality, identified from a median split of current income. It is not the dose-response of any particular cash transfer, and ENEM scores embody years of accumulated schooling that a transfer near exam time could not reach. The inference therefore runs through the quantity a transfer would operate on: the causal footprint of income position itself, which we

![](/documents/24a2cddc-d0f2-40e1-b7da-1b12e3b5c407/images/image_003.jpg)
Figure 3: Assumed causal structure. $X$ is the observed pre-treatment adjustment set; $U$ is unobserved family background (dashed), the confounder against which Table 5 shows the estimate is fragile. Household assets $M$ are the measured mediator. Schooling $S$ has a dual status: a mediator on the $T \rightarrow S \rightarrow Y$ path, and a conduit of confounding through $U \rightarrow S \rightarrow Y$; neither $S$ nor $U$ is adjusted for, so the estimated "direct" effect pools the unmeasured pathways.

find to be modest, hardly transmitted through the household assets we can measure, and fragile to the family advantage income accompanies. On that evidence, income transfers alone are a weak lever for closing the ENEM gap.

**Feedback**:
Section 5.4’s cash-transfer conclusion may exceed the estimand. The estimated contrast is a binary difference in current relative income position within a municipality, not the effect of a transfer of absolute resources; cash policies may differ by size, duration, timing, targeting, and whether they change relative rank. The evidence supports caution against reading predictive importance as cash-transfer effectiveness, but it does not directly evaluate cash transfers as interventions.

---

### 6. Incorrect combination of selection and treatment weights

**Status**: [Pending]

**Quote**:
> We form stabilised inverse-probability-of-completion weights, $\hat{w}_{i}^{\text {sel }}=\operatorname{Pr}(S=1) / \hat{\operatorname{Pr}}(S= 1 \mid Z_{i}$ ). These reweight the analytic sample toward the registrant population on observables. In the selection-corrected estimates we multiply the treatment weights above by $\hat{w}^{\text {sel }}$, stacking the two weighting schemes.

**Feedback**:
Section 3.3 leaves a potentially important implementation issue unresolved. If the selection-corrected analysis reuses propensity scores estimated only among complete-test-takers and then averages predicted contrasts unweighted over complete cases, the resulting quantity would not generally equal the registrant-population ATE. The method needs to make clear whether the treatment propensity and final g-computation/standardization are defined for the registrant population or are selection-weighted over complete cases.

---

### 7. 5.3 treats schooling as a mediator despite timing concerns

**Status**: [Pending]

**Quote**:
> - School quality and type-part mediator, part confounding conduit. To the extent higher current income buys access to better schooling that raises scores, schooling is on the causal pathway, and adjusting for it would block a channel of the very effect we estimate. But school placement also reflects prior socioeconomic trajectory, neighbourhood sorting, and family preferences that predate the income measure; on that margin it transmits family background rather than income, and its omission contributes to confounding rather than mechanism. We do not adjust for it, prioritising the total effect; the cost is that the direct effect mixes these two roles, a separation our data cannot make (Figure 3).

**Feedback**:
Section 5.3’s treatment of school quality/type as partly on the $T \rightarrow S \rightarrow Y$ pathway is temporally ambiguous. Because the treatment is current above-median income at ENEM registration, much of school type and accumulated school quality may predate the measured treatment and reflect prior income or family background rather than a downstream consequence of current income.

---

### 8. Selection correction needs a clearer estimand in Section 3.3

**Status**: [Pending]

**Quote**:
> The analytic sample contains only candidates present for all exam components, an income-graded selection (Section 2) that is post-treatment and so cannot simply be ignored [19]. On the full registrant population of the five municipalities-reconstructed from the raw microdata without the presence filter-we fit a logistic model of completion on the registration covariates $Z_{i}=\left(X_{i}\right.$, income per capita $_{i}$, household size $\left._{i}\right)$ : a strictly larger set than the causal adjustment vector $X_{i}$, since the selection model may (and should) condition on the continuous treatment-defining variable itself. We form stabilised inverse-probability-of-completion weights, $\hat{w}_{i}^{\text {sel }}=\operatorname{Pr}(S=1) / \hat{\operatorname{Pr}}(S= 1 \mid Z_{i}$ ). These reweight the analytic sample toward the registrant population on observables. In the selection-corrected estimates we multiply the treatment weights above by $\hat{w}^{\text {sel }}$, stacking the two weighting schemes.

**Feedback**:
Section 3.3 leaves the completion-weighted analysis insufficiently tied to a precise estimand. The paragraph says the completion weights reweight complete cases toward the registrant population and are multiplied by the treatment weights, but it does not state the selection-exchangeability condition for non-completers or specify how the final standardization is taken. Because the outcome model allows $T \times X$ heterogeneity, it matters whether the AIPW + selection column averages over registrants, selection-weighted complete cases, or unweighted complete-test-takers.

---

### 9. Flawed reasoning regarding confounding strength of residual ability

**Status**: [Pending]

**Quote**:
> If "ability" means the student's residual ability-the child-specific component left after conditioning on parental education and the other covariates-then its two margins are plausibly asymmetric: it explains a substantial share of score variation but little of whether the household sits above or below its community's income median, since a teenager's own ability does not determine the family's economic position. On that reading, which we advance as an argued assumption rather than an established fact, its confounding strength is bounded below that of parental education, and the $1 \times$ benchmark above is conservative as a proxy for it.

**Feedback**:
The discussion of residual ability overstates what follows from asymmetric associations. In the partial $R^2$ sensitivity framework, omitted-variable bias depends on the product of the confounder’s partial association with treatment and with outcome. A weak association with income therefore does not by itself show that residual ability is bounded below parental education as a confounder unless the relevant partial $R^2$ values are quantified or otherwise justified. This point would be safer framed as a substantive assumption rather than as a bound.

---

### 10. Section 3.1: binary income treatment needs a clearer version

**Status**: [Pending]

**Quote**:
> We work in the potential-outcomes framework [14, 3]. For candidate $i$ let $T_{i} \in\{0,1\}$ indicate above-median household income per capita within the candidate's municipality, $Y_{i}$ the ENEM score, and $Y_{i}(1), Y_{i}(0)$ the potential scores under each treatment level. Our target is the average treatment effect within each municipality,

$$
\tau=\mathbb{E}\left[Y_{i}(1)-Y_{i}(0)\right],
$$

estimated separately for the five sites rather than pooled, so that $\tau$ is interpreted locally and its cross-site stability is an empirical finding rather than an assumption (Section 2). Because treatment is a within-community median split of a continuous variable, $\tau$ is the effect of moving from the lower to the upper half of the local income distribution-of relative economic position-not of a marginal real or of any specific income level.

**Feedback**:
The binary income treatment would be stronger if the estimand specified what version of the upper- versus lower-half income condition $Y_i(1)$ and $Y_i(0)$ refer to. Because each category contains many income levels and correlated bundles of advantage, the SUTVA statement that above-median income is a single, common condition is doing substantive work; without a stochastic or otherwise explicit regime, the ATE is best read as a contrast between observed income-position regimes rather than a specific income intervention.

---

### 11. Confounded comparison between predictive and causal models

**Status**: [Pending]

**Quote**:
> Figure 1: Predictive dominance versus causal modesty. (A) Household income per capita is the strongest predictor of ENEM performance in a gradient-boosted model (XGBoost gain; Supplementary Table .6). (B) The same variable's causal footprint is modest: the raw within-municipality gap between above- and below-median households ( $0.60-0.72 \mathrm{SD}$ ) roughly halves after adjustment for pre-treatment confounders, to a consistent $\approx 0.37 \mathrm{SD}$ across five heterogeneous municipalities. Predictive rank does not translate into causal magnitude.

**Feedback**:
The predictive-causal contrast in Figure 1 is potentially confounded by differing operationalizations. Panel A reports XGBoost gain for continuous household income in a classifier for scoring above 650, whereas Panel B reports the adjusted effect of a binary above-median-income treatment on continuous mean score. The raw-versus-adjusted comparison in Panel B is internally aligned, but the figure's broader predictive-versus-causal interpretation does not isolate association versus causation alone.

---

### 12. Section 4.3 blurs the material-channel conclusion

**Status**: [Pending]

**Quote**:
> Every ACME confidence interval excludes zero, but the channel is not robust: stress-testing sequential ignorability with the sensitivity parameter $\rho$ shows that a residual mediator-outcome correlation of only $0.05-0.10$ would drive the ACME to zero in every city (Supplementary Table .12). Unobserved factors that raise both a household's assets and its student's score-longerrun family wealth being the obvious candidate-would inflate the measured ACME, so the true material share is, if anything, smaller than Table 4 reports. Between roughly $\mathbf{7 9 \%}$ and 94\% of the effect bypasses the measured assets, operating through channels the durable-goods count does not capture-which include non-material transmission, but also purchased educational inputs the mediator misses (Section 5).

One caveat deserves emphasis: what this decomposition identifies is the channel through measured durable goods, not "the material channel" in general, and two known distortions pull its estimate in opposite directions. On one side, the mediator is a single, coarse proxy, and under classical measurement error the attenuation would make the true durable-goods share somewhat larger than measured. On the other, durable goods are a stock, accumulated substantially out of past income; to the extent the count proxies longer-run family wealth rather than what current income buys, and to the extent mediator-outcome confounding operates (the $\rho$ analysis above), the measured share overstates the current-income material channel. We therefore do not read Table 4 as a bound in either direction, but as the share transmitted through the one material pathway we can observe. Crucially, the mediator also omits purchased educational services-private schooling, tutoring, preparatory courses, transport-so the large direct effect is unmeasured, not automatically non-material.

**Feedback**:
Section 4.3 clearly supports the narrower finding that measured durable goods mediate only a small share of the income effect. The broader mechanism claim is less stable: the sentence that the “true material share is, if anything, smaller than Table 4 reports” sits uneasily with the next paragraph’s statement that measurement error and stock/confounding issues pull in opposite directions, that Table 4 is not a bound, and that omitted purchased educational services may also be material.

---

### 13. 5.2 overreads the direct effect as non-material

**Status**: [Pending]

**Quote**:
> The mediation decomposition alone cannot separate the two. What tilts our reading toward the second is the conjunction with the sensitivity analysis: the effect is fragile to exactly the family-background confounding that non-material advantage implies, and that fragility is estimated without reference to the mediator. On this reading income is substantially a marker of these resources rather than their source-correlated with them because the same family background produces both-which is precisely why intervening on income alone would be expected to move achievement little.

**Feedback**:
Section 5.2 may overstate what the sensitivity analysis adds to the interpretation of the direct effect. Fragility to family-background confounding supports the idea that the adjusted income estimate may partly proxy omitted family advantage, but it does not by itself distinguish non-material channels from unmeasured material investments such as tutoring, private schooling, transport, or neighbourhood access.

---

### 14. Mismatched estimand in selection-corrected g-computation

**Status**: [Pending]

**Quote**:
> Second, we fit by weighted least squares, under the weights $\hat{w}_{i}$, an outcome regression of $Y$ on treatment fully interacted with the covariates, $Y \sim T \times X$, and recover the effect by g-computation:

$$
\hat{\tau}=\frac{1}{N} \sum_{i=1}^{N}\left[\hat{m}_{1}\left(X_{i}\right)-\hat{m}_{0}\left(X_{i}\right)\right],
$$

**Feedback**:
For the selection-corrected estimates, the target of the outer g-computation average should be made explicit. If the aim is a registrant-population ATE, selection weights need to enter not only the weighted outcome regression but also the marginal averaging over $X$; otherwise the fitted effects are averaged over the complete-test-taker covariate distribution.

---

### 15. Mediation assumptions are compressed in Section 3.4

**Status**: [Pending]

**Quote**:
> To ask how income raises scores, we decompose its total effect into an indirect path through household material resources and a direct path through everything else, using the causal-mediation framework of [10]. The mediator is a count of household durable goods- the most direct proxy the questionnaire offers for the "purchasing-power" channel. Its temporal status deserves candour: durable goods are a stock, accumulated substantially out of past income, so treating the count as strictly downstream of current relative income is an approximation. To the extent the stock instead proxies longer-run family wealth, it behaves partly as a pre-treatment background variable, and the estimated indirect path overstates the channel through which current income buys resources-a conservative direction for our conclusion, which turns on that channel being small (Section 4). We fit a mediator model $M \sim T+X$ and an outcome model $Y \sim T+M+X$, with
parental education among the confounders $X$ in both, and estimate the average causal mediated effect (ACME) and average direct effect (ADE) by nonparametric bootstrap (2,000 resamples, percentile intervals); the models are fitted unweighted, so the total effect decomposed is the OLS benchmark of Table 3. Identification additionally requires sequential ignorability-no unobserved confounding of the mediator-outcome relationship given $T$ and $X$ [10]-the analysis's strongest assumption, which we stress-test with the mediation sensitivity parameter $\rho[20]$ (Supplementary Table .12).

**Feedback**:
Section 3.4 states the mediation identification requirement too narrowly. For the ACME/ADE to have a causal interpretation, the analysis also needs treatment ignorability for the mediator process and no treatment-induced confounder of the mediator-outcome relation, in addition to no unobserved mediator-outcome confounding given $T$ and $X$. This matters because durable goods are acknowledged to be partly a stock of prior wealth, so the treatment-to-mediator pathway is not a clean current-income mechanism.

---

### 16. Introduction overstates the compositional share

**Status**: [Pending]

**Quote**:
> Climbing the ladder deflates the naive reading at every step. The within-municipality gap between students above and below the local median income is 56-72 points; after adjustment, roughly half survives-a consistent causal estimate of about 35 points, or $\approx 0.37$ of a standard deviation, stable across all five municipalities and robust to completion selection (reweighting moves it by about two to three points). The mechanism, however, is not what a material reading would predict: measured household assets medi-
ate only about a tenth of the effect, leaving it overwhelmingly direct with respect to that mediator-operating through channels we do not observe, which include non-material transmission but also purchased educational inputs the asset count misses. And the surviving estimate is fragile: an unobserved confounder no stronger than parental education would be sufficient to erase it in most of the five municipalities. The most-cited candidate, innate ability-understood as the child-specific residual after conditioning on parental education-is partly defused, since it predicts scores but bears weakly on household income; broader family background, of which inherited endowments are one component, does not enjoy that reprieve.

Taken together, these results recast the income-achievement gap. Most of it is compositional; the part plausibly caused by income is modest, does not run through the household assets income buys, and cannot be cleanly separated from the family advantage income accompanies.

**Feedback**:
The statement that “Most of it is compositional” appears stronger than what the adjusted point estimates alone show. The AIPW estimates leave roughly half of the within-municipality raw gap, and in several sites the adjusted effect is larger than the raw-minus-adjusted remainder. If “compositional” is meant to include sensitivity-based concerns about unobserved family-background confounding, that interpretation should be distinguished from the observed-covariate adjustment results.

---

### 17. Sensitivity claim in the Highlights is too absolute

**Status**: [Pending]

**Quote**:
> - Income tops predictive models of ENEM, but its adjusted effect is $\approx 0.37 \mathrm{SD}$.
- Household assets transmit only about a tenth; the rest is direct, unmeasured.
- The effect is fragile: confounding as strong as parental education erases it.
- Consistent across five municipalities; robust to exam-completion selection.
- Under either reading, income transfers alone are a weak lever for the gap.

**Feedback**:
The Highlight’s sensitivity bullet is slightly too broad: a parental-education-strength confounder erases or renders non-robust the estimate in most municipalities, but the paper reports a remaining positive adjusted effect in Imperatriz and a borderline positive value in Caruaru. The compressed statement should not imply erasure across all five sites.

---

### 18. SUTVA violation from dichotomizing continuous income

**Status**: [Pending]

**Quote**:
> Identification rests on three standard assumptions, which we state plainly because the analysis is designed around their credibility. (i) SUTVA: one candidate's treatment does not affect another's score, and "above-median income" denotes a single, common condition.

**Feedback**:
The SUTVA wording overstates what the binary treatment can establish. Dichotomizing continuous income does not by itself invalidate the analysis, but treating above-median income as a single, common condition requires either a no-relevant-versions assumption or a defined regime over the income levels and associated bundles of advantage contained in the upper-half category.

---

### 19. Section 4.2 overstates the completion-selection check

**Status**: [Pending]

**Quote**:
> Second, correcting for the income-graded exam-completion selection documented in Section 2 moves the estimates by at most about three points (Table 3), so differential attrition does not drive the result. A robustness check that adds household size to the adjustment set-it enters the treatment definition as the per-capita denominator, and the completion model, but is not obviously pre-treatment-leaves the Southern estimates essentially unchanged and, if anything, raises the Northeastern ones by $4-5$ points (Supplementary Table .11); nowhere does it shrink the effect. Across all five sites, roughly half of the within-municipality gap survives adjustment, settling at $\approx 0.37 \mathrm{SD}$ (Figure 1B).

**Feedback**:
The completion-selection conclusion is somewhat stronger than the weighting exercise establishes. The inverse-probability-of-completion weights can address selection only on observed registration variables included in the completion model, so the small movement in Table 3 supports robustness to observed completion imbalance, not to unobserved completion-related factors such as motivation, preparedness, or work constraints.

---

### 20. Ambiguous confounder/mediator role in Section 5.5

**Status**: [Pending]

**Quote**:
> Were INEP to collect culturalcapital and home-environment items in the vein of PISA's ESCS index-books in the
home, study routines, parental expectations and involvement-and to enable schoollevel linkage and longitudinal follow-up [23], the same new variables would (i) shrink the family-background confounding that makes our estimate fragile, tightening the causal claim, and (ii) open the mechanism of the direct effect, distinguishing cultural from material transmission. Confounding control and mechanism identification are, here, the same measurement problem.

**Feedback**:
The data agenda in Section 5.5 could more clearly distinguish baseline from downstream measures. Cultural-capital and home-environment constructs such as books in the home, study routines, and parental involvement would reduce family-background confounding only insofar as they are measured as pre-treatment background variables; they would identify mechanisms only insofar as they are measured as post-treatment or longitudinal pathways. As phrased, the claim that the same variables would do both jobs risks blurring the paper’s otherwise careful distinction between confounders and mediators.

---

### 21. Introduction treats residual ability as settled

**Status**: [Pending]

**Quote**:
> And the surviving estimate is fragile: an unobserved confounder no stronger than parental education would be sufficient to erase it in most of the five municipalities. The most-cited candidate, innate ability-understood as the child-specific residual after conditioning on parental education-is partly defused, since it predicts scores but bears weakly on household income; broader family background, of which inherited endowments are one component, does not enjoy that reprieve.

Taken together, these results recast the income-achievement gap. Most of it is compositional; the part plausibly caused by income is modest, does not run through the household assets income buys, and cannot be cleanly separated from the family advantage income accompanies.

**Feedback**:
The introduction’s statement about residual ability may read too strongly. Because ability is unobserved, the claim that child-specific residual ability bears weakly on household income is an argued assumption rather than an empirical result; the later sensitivity discussion makes this distinction, but the introductory summary could otherwise seem to narrow the unobserved-confounding threat more than the data allow.

---

### 22. Table S6 overstates the household-size robustness check

**Status**: [Pending]

**Quote**:
> Household size occupies an ambiguous position in the design: it enters the treat- ment definition (as the denominator of income per capita) and the completion model, but not the primary adjustment set, whose covariates are restricted to unambiguously pre-treatment characteristics. Table .11 re-estimates the AIPW effect with household size added to both the propensity and outcome models. The Southern estimates are essentially unchanged; the Northeastern ones rise by $4-5$ points. Nowhere does the adjustment shrink the effect, so its exclusion from the primary specification is, if anything, conservative.

**Feedback**:
Table S6's statement that excluding household size is “if anything, conservative” is stronger than the robustness check establishes. Because household size is described as causally ambiguous and is mechanically part of the per-capita-income treatment definition, the larger estimates in the household-size specification do not by themselves establish the direction of bias in the primary specification. The check more directly supports the narrower point that adding household size does not materially attenuate the estimated effect; in Londrina, the estimate is also slightly lower rather than higher.

---
