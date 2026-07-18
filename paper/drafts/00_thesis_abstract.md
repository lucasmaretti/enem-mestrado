# Paper — âncora (tese + abstract)

Narrativa: "importância preditiva ≠ importância causal/de política". Substância à
frente, escada de Pearl como lente. Ver `memory/paper_strategy.md` para o contexto.

## Parágrafo-tese (o que toda secção serve)

Modelos preditivos identificam a renda familiar como o correlato mais forte do
desempenho no ENEM, sugerindo-a como alavanca óbvia de política. Mas subir da
predição à intervenção esvazia essa leitura: o efeito causal da renda (acima da
mediana local) é modesto (~0,37 DP), consistente em cinco municípios diversos e —
crucialmente — **não é transmitido por recursos materiais observáveis** (~10%
mediado) e é **sensível a confundimento de fundo familiar** da magnitude da
escolaridade dos pais. O gap renda–desempenho é, em larga medida, a assinatura de
uma **vantagem familiar não-material** que a renda apenas sinaliza, não constitui —
o que implica que transferências de renda, isoladamente, são um instrumento
ineficiente para o fechar.

## Abstract (DRAFT ~190 palavras)

Family income is the strongest individual-level predictor of performance on
Brazil's national exam (ENEM), a pattern often read as a mandate for income-based
policy. We ask how much of this association is causal, through what channels it
operates, and how robust it is to unobserved confounding. Using ENEM 2023
microdata for five municipalities spanning regions and income levels, we estimate
the effect of above-median household income with propensity-score matching and
augmented inverse-probability weighting, decompose it via causal mediation, and
stress-test it with formal sensitivity analysis. The causal effect is modest and
consistent across contexts (~0.37 SD) and robust to differential exam-completion
selection. However, observable material resources mediate only ~10% of it, and the
estimate is sensitive to unobserved confounding no stronger than parental education.
We argue the income–achievement gap is largely a signature of non-material family
advantage that income proxies but does not constitute. The findings caution against
reading predictive importance as causal or policy importance, and imply that income
transfers alone are an inefficient lever for closing achievement gaps in highly
unequal settings.

## Números-chave (verificados na re-análise)

- Efeito ajustado (AIPW): ~32–36 pts (~0,37 DP); 5 cidades; AIPW≈PSM≈OLS.
- Deflação dentro da cidade: gap bruto acima/abaixo mediana 56–72 pts → ~35 (~metade sobrevive).
- Gap bruto nacional extremos: ~166 pts (motivação descritiva, contraste distinto).
- Mediação por bens: ~6–21% (mediano ~11%); efeito ~79–94% direto.
- sensemakr: RV(q=1) ~15,5–17,5%; confundidor 1× educ_pais → efeito ~0 na MAIORIA (3/5:
  Jundiaí, Londrina, Sobral); borderline Caruaru; sobrevive em Imperatriz (+13).
- Robusto a seleção: IPW de completude move o efeito ≤~3 pts (máx Londrina ~2,8).
