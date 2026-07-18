# 5. Discussion (DRAFT v1)

> Notas: `[CIT: ...]` = referência a localizar. Inglês = língua-alvo. Esta secção carrega
> o argumento substantivo; segue o plano acordado (OVB classificados → política → agenda
> de dados INEP → limitações → lição metodológica). Mensagem em DOIS níveis: manchete
> substantiva (renda→ENEM) + alma metodológica (preditivo ≠ causal/política).

---

## 5.1 The income–achievement gap, recast

Read together, the results overturn the policy reading that the predictive evidence
invites. Household income is the strongest single predictor of ENEM performance, and the
raw within-municipality gap it marks is large—0.6 to 0.7 of a standard deviation. Yet
climbing from prediction to intervention deflates that gap at every step. The part
plausibly *caused* by relative income is modest and remarkably stable across five
diverse municipalities (~0.37 SD); it runs only marginally through the material
resources income can buy (a tenth of the effect, at most a fifth); and it cannot be
cleanly separated from the family advantage income merely accompanies. The
income–achievement gap is, in large part, a **signature of non-material family
advantage that income proxies but does not constitute**.

## 5.2 What is in the direct effect?

Most of the estimated effect is *direct*—it does not pass through observed household
assets—which is to say it operates through channels we did not measure. That a material
reading fails does not make the effect mysterious; it relocates it. The most credible
occupants of this black box are the non-material transmissions long emphasized in the
sociology of education: the cultural capital, linguistic repertoire, academic
expectations, and home routines through which advantaged families convert standing into
achievement [CIT: Bourdieu, 1986; Lareau, 2003; Coleman, 1966]. On this reading income
is a *marker* of these resources rather than their source—correlated with them because
the same family background produces both—which is precisely why intervening on income
alone would be expected to move achievement little.

## 5.3 Not all omitted variables are alike

Any observational claim invites the question of what was left out, but the omitted
variables differ in kind, and conflating them obscures where the estimate is actually
vulnerable. A **confounder** is a common cause of income and achievement; its omission
biases the effect and is the threat our sensitivity analysis addresses. A **mediator**
lies on the causal pathway; it is *not* a source of omitted-variable bias—routing the
effect through it is part of explaining the mechanism, not a flaw in the total-effect
estimate. We classify the leading candidates accordingly.

- **Family background and cultural capital** — *confounder, strong.* A common cause of
  both household income and child achievement, and the most plausible candidate to reach
  the ~1× parental-education benchmark at which our estimate vanishes (§3.4). This is the
  live threat to the causal claim, and we do not claim to have eliminated it.
- **Innate ability** — *confounder, weak on the margin that matters.* The objection most
  often raised, but its leverage is limited: ability bears strongly on scores yet weakly
  on whether a *household* sits above its community's income median (§3.4). It is a
  weaker confounder than family background, not a stronger one.
- **School quality and type** — *plausibly a mediator, not a confounder.* If higher
  income buys access to better schooling that in turn raises scores, school quality is on
  the pathway; its omission does not bias the total effect we estimate, and it is one
  reason the direct effect is large. (We do not adjust for it precisely so as not to
  block this channel.)
- **Neighborhood** — *confounder, moderate.* A common cause via local amenities and
  peers, partly absorbed by the within-municipality design but not fully.

The classification carries the section's point: the estimate's fragility is concentrated
in *family-background* confounding, not in ability, and part of what looks like
"unexplained" direct effect is mechanism (schooling) rather than bias.

## 5.4 Policy implications

The policy inference the predictive evidence suggests—that transferring income is an
efficient way to raise scores—does not survive the climb. The causal effect of relative
income is modest, largely bypasses the resources income can buy, and is fragile to the
family advantage income accompanies. **Income transfers alone are therefore a weak lever
for closing the ENEM gap.** The conclusion is, notably, robust to the analysis's own
chief limitation: if part of the estimated effect is in fact unobserved family
background rather than income, then transfers would do *even less*. The argument cuts in
one direction.

This is not an argument against redistribution, which rests on grounds—poverty
reduction, welfare—independent of test scores; it is an argument against *targeting the
achievement gap through cash alone*. The mechanism evidence points elsewhere: toward
levers that act on the non-material channels and on schooling, including school-quality
equalization (which our classification places on the causal pathway) and programs that
build the cultural and engagement resources income merely proxies [CIT: family-
engagement / early-literacy interventions].

## 5.5 A measurement and data agenda for INEP

The direct effect is a black box largely because the data lack the variables that would
open it. We see a single agenda serving two ends at once. Were INEP to collect
cultural-capital and home-environment items in the vein of PISA's ESCS index—books in
the home, study routines, parental expectations and involvement—and to enable
school-level linkage and longitudinal follow-up [CIT: OECD PISA ESCS; INEP], the same
new variables would (i) shrink the family-background confounding that makes our estimate
fragile, tightening the causal claim, and (ii) open the mechanism of the direct effect,
distinguishing cultural from material transmission. Confounding control and mechanism
identification are, here, the same measurement problem.

This agenda presupposes data that researchers can actually use. The recent tightening of
access to INEP's educational microdata (§1) cuts directly against it, discouraging the
very research that would refine these estimates and compromising the reproducibility on
which cumulative evidence depends [CIT: OK Brasil, 2026]. Better measurement and open,
reproducible access are complementary requirements, not competing ones.

## 5.6 Limitations

Our conclusions are bounded in several ways. The socioeconomic variables are
self-reported and subject to measurement error. Exam-completion selection is addressed
by reweighting, but only on observed characteristics. Unobserved confounding is the
central limitation: we quantify rather than remove it, and family background remains a
live threat (§3.4). External validity is limited—five municipalities are not a national
sample, and the cross-site consistency we report is suggestive of a stable local effect,
not a population estimate. Treatment is a binary median split that simplifies a
continuous relationship, so the estimand is the effect of relative position rather than
of a dose of income. Finally, the mediation analysis rests on sequential ignorability, a
strong assumption that tolerates only modest mediator–outcome confounding (§4.5).

## 5.7 The broader lesson

The study is, at one level, an account of how much of Brazil's income–achievement gap is
causal and what transmits it. At another, it is a cautionary case about a habit of
inference that grows more common as machine-learning models enter policy analysis:
reading **predictive importance as causal or policy importance**. A variable can top
every predictive model and still be a poor lever, because prediction rewards a variable
for *proxying* a web of advantages whereas policy requires it to *produce* the outcome.
Income on the ENEM is exactly such a variable. Distinguishing the two is not a
methodological nicety to be added after the fact; it is the difference between a finding
and a mistake, and—as Pearl's ladder insists—it requires climbing from association to
intervention before any policy claim is made.
