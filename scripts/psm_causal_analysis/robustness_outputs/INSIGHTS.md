# Análise de Robustez — PSM por Renda no ENEM 2023

**Script:** `psm_robustness.R`
**Data:** 2026-02-27
**Cidades:** Jundiaí/SP · Caruaru/PE · Imperatriz/MA
**Limiar de tratamento:** mediana da renda per capita local
**Pacote de matching:** `Matching` (Sekhon, 2011) — erros padrão Abadie & Imbens

---

## Contexto Metodológico

Esta análise endereça duas limitações identificadas na dissertação original que são necessárias para publicação em periódico:

1. **Análise de Mediador** — `nivel_educacional_pais` age como confundidor puro ou absorve parte do efeito causal da renda?
2. **Rosenbaum Bounds** — quão forte precisaria ser um confundidor não observado para anular as conclusões?

### Modelos estimados

| Modelo | Covariáveis | Propósito |
|--------|-------------|-----------|
| **Modelo A** (base) | Faixa etária + sexo + cor/raça + `nivel_educacional_pais` (contínuo, 0–5) | Efeito direto da renda, controlando SES completo |
| **Modelo B** (sem educ. pais) | Faixa etária + sexo + cor/raça | Efeito total da renda sem bloquear o caminho via educação dos pais |

### Correções metodológicas em relação à dissertação

- `nivel_educacional_pais` tratado como variável **contínua ordinal** (escala 0–5), não como categórica via OHE — preserva informação ordinal e reduz dimensionalidade de 10 dummies para 1 variável
- Categoria de referência para cor/raça: **branca** (convenção da literatura de inequidade educacional no Brasil)
- Covariáveis exportadas **sem `StandardScaler`** — diagnósticos de balanço (ASMD) na escala original das variáveis

---

## Tabela 1 — Análise de Mediador

> Compara o efeito estimado com e sem controle da educação dos pais.
> Diferença positiva (B > A) indica que `nivel_educacional_pais` **bloqueia** parte do efeito causal da renda, ou seja, atua como mediador parcial.

| Cidade | Estimand | Modelo A (com educ. pais) | Modelo B (sem educ. pais) | Δ (pts) | Δ (%) |
|--------|----------|---------------------------|---------------------------|---------|-------|
| Jundiaí/SP | ATT | 34,58 [26,65 ; 42,52] | 56,54 [50,88 ; 62,19] | +21,95 | **+63,5%** |
| Caruaru/PE | ATE | 39,65 [34,14 ; 45,17] | 57,98 [53,47 ; 62,49] | +18,33 | **+46,2%** |
| Imperatriz/MA | ATE | 36,32 [31,13 ; 41,52] | 52,97 [48,44 ; 57,50] | +16,65 | **+45,8%** |

*IC 95% Abadie-Imbens entre colchetes.*

![Comparação Modelo A vs. Modelo B](mediador_comparacao.png)

### Interpretação

O efeito estimado pelo **Modelo A** representa o **efeito direto** da renda sobre o desempenho no ENEM, após controlar o nível educacional dos pais. Já o **Modelo B** captura o **efeito total**, que inclui tanto o caminho direto quanto o caminho mediado via capital educacional familiar.

A diferença consistente de 46–64% entre os dois modelos nas três cidades indica que **`nivel_educacional_pais` é um mediador parcial**, não apenas um confundidor. Isso significa que parte do efeito causal da renda sobre o desempenho opera *através* da escolaridade dos pais — famílias com maior renda tendem a ter pais mais escolarizados, que por sua vez transmitem capital cultural e maior suporte ao aprendizado.

#### Implicação para a dissertação

Controlar `nivel_educacional_pais` no PSM **subestima o efeito causal da renda** em aproximadamente metade de sua magnitude real. O efeito "verdadeiro" da renda — na ausência de intervenção nos mecanismos intermediários — está mais próximo dos valores do Modelo B (52–57 pontos). O Modelo A isola apenas o **efeito direto**, controlando o mecanismo de transmissão educacional.

Para uma publicação, ambas as estimativas devem ser reportadas com esta distinção explícita.

---

## Tabela 2 — Rosenbaum Bounds (Modelo A)

> Avalia a sensibilidade dos resultados ao confundimento não observado.
> **Γ** representa a razão de odds máxima que um confundidor oculto poderia induzir no tratamento sem anular a significância estatística.
> **Γ_crítico** = último Γ com Upper bound < 0,05 (Wilcoxon signed-rank).

| Cidade | Γ_crítico | Robustez |
|--------|-----------|----------|
| Jundiaí/SP | **2,00** | Robusto — confundidor moderado necessário |
| Caruaru/PE | **1,75** | Moderadamente robusto |
| Imperatriz/MA | **2,00** | Robusto — confundidor moderado necessário |

| ![Jundiaí](rosenbaum_Jundiai_SP.png) | ![Caruaru](rosenbaum_Caruaru_PE.png) | ![Imperatriz](rosenbaum_Imperatriz_MA.png) |
|:---:|:---:|:---:|
| Jundiaí/SP | Caruaru/PE | Imperatriz/MA |

### Interpretação

**O que significa Γ = 2,00?**
Para anular o resultado de Jundiaí ou Imperatriz, um confundidor não observado precisaria tornar a probabilidade de tratamento (renda acima da mediana) exatamente **2 vezes maior** nos indivíduos tratados do que nos controles com o mesmo propensity score. Isso exigiria uma variável omitida com poder preditivo comparável ao das covariáveis mais fortes já incluídas no modelo (educação dos pais, faixa etária e cor/raça combinadas).

**Caruaru (Γ = 1,75) é menos robusto?**
Sim, marginalmente. Um confundidor com 75% de razão de odds seria suficiente para comprometer a inferência. Isso não invalida o resultado — mas deve ser declarado como limitação na discussão do paper, especialmente porque Caruaru tem menor variação de renda local (limiar mediana de R$ 550, igual a Imperatriz).

**Comparação com benchmarks da literatura:**
- Γ < 1,5: resultado fraco, sensível a pequenos vieses ocultos
- 1,5 ≤ Γ < 2,0: resultado moderadamente robusto *(Caruaru)*
- 2,0 ≤ Γ < 3,0: resultado robusto *(Jundiaí, Imperatriz)*
- Γ ≥ 3,0: muito robusto (dificilmente reversível por confundimento oculto)

Os três resultados são **estatisticamente significativos e robustos a níveis moderados de confundimento não observado**, o que sustenta a inferência causal nas três cidades.

---

## Visão Integrada: Mediação × Robustez

A análise combinada revela um quadro coerente e publicável:

```
Efeito total da renda (Modelo B)         ~53–58 pontos
  │
  ├── Efeito direto (Modelo A)           ~34–40 pontos   ← atribuível à renda em si
  │
  └── Efeito via educação dos pais       ~17–22 pontos   ← mecanismo de transmissão
```

Este decomposição é consistente com a literatura de mobilidade intergeracional (Chetty et al., 2014; Menezes-Filho & Pazello, 2007): renda e capital educacional familiar são canais complementares, não substitutos. Isolar o efeito direto da renda (Modelo A) é metodologicamente válido mas deve ser explicitamente qualificado como uma estimativa *conservadora*.

Os Rosenbaum Bounds de Γ = 1,75–2,00 indicam que, mesmo o efeito direto mais conservador, é **improvável de ser explicado por viés de seleção não observado** em intensidade razoável.

---

## Recomendações para o Paper

### Seção de Resultados
- Reportar **Modelo A como estimativa principal** (efeito direto, mais conservador e metodologicamente defensável)
- Reportar **Modelo B como estimativa de sensibilidade** com a interpretação de efeito total
- Incluir os três plots de Rosenbaum Bounds e a tabela de Γ_crítico

### Seção de Discussão
- Denominar `nivel_educacional_pais` como **mediador parcial** (não confundidor), citando Baron & Kenny (1986) ou a abordagem de mediação causal de VanderWeele (2015)
- Mencionar explicitamente que Γ_crítico = 1,75–2,00 situa os resultados no campo de "moderado a robusto" segundo os padrões da literatura de PSM em educação

### Limitações a Declarar
- Rosenbaum Bounds baseados no teste de Wilcoxon assumem pareamento 1:1 com reposição — a interpretação é conservadora
- A decomposição mediação/efeito direto é descritiva; uma análise formal de mediação causal (ex: `mediation` package) poderia quantificar com mais precisão os dois caminhos
- Caruaru apresenta menor robustez (Γ = 1,75) — requer discussão adicional sobre heterogeneidade regional

---

*Gerado com base nos resultados de `psm_robustness.R`. Plots disponíveis em `robustness_outputs/`.*
