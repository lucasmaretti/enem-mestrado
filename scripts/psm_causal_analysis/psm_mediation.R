# =============================================================================
# PSM: Análise de Mediação Formal (Imai et al., 2010)
#
# Decompõe o efeito total da renda sobre o desempenho no ENEM em:
#   - ACME (Average Causal Mediation Effect): efeito indireto via educação dos pais
#   - ADE  (Average Direct Effect): efeito direto da renda, não mediado
#
# Premissa central (sequential ignorability):
#   1. Dado as covariáveis, renda é ignorável em relação ao desfecho
#   2. Dado as covariáveis e renda, nivel_educacional_pais é ignorável
#      em relação ao desfecho
# A segunda premissa é a mais forte e deve ser declarada como limitação.
#
# Referência: Imai, Keele & Tingley (2010). A general approach to causal
#   mediation analysis. Psychological Methods, 15(4), 309-334.
# =============================================================================

library(mediation)
library(ggplot2)

set.seed(123)

OUTPUT_DIR <- "robustness_outputs"

# =============================================================================
# CONFIGURAÇÃO DAS CIDADES
# =============================================================================

cidades <- list(
  list(
    nome     = "Jundiai_SP",
    label    = "Jundiaí/SP",
    arquivo  = "jundiai/dataframe_mediana_jundiai.csv",
    estimand = "ATT"
  ),
  list(
    nome     = "Londrina_PR",
    label    = "Londrina/PR",
    arquivo  = "londrina/dataframe_mediana_londrina.csv",
    estimand = "ATE"
  ),
  list(
    nome     = "Caruaru_PE",
    label    = "Caruaru/PE",
    arquivo  = "caruaru/dataframe_mediana_caruaru.csv",
    estimand = "ATE"
  ),
  list(
    nome     = "Sobral_CE",
    label    = "Sobral/CE",
    arquivo  = "sobral/dataframe_mediana_sobral.csv",
    estimand = "ATE"
  ),
  list(
    nome     = "Imperatriz_MA",
    label    = "Imperatriz/MA",
    arquivo  = "imperatriz/dataframe_mediana_imperatriz.csv",
    estimand = "ATE"
  )
)

# Covariáveis demográficas (sem o mediador)
demograficas <- c(
  "faixa_etaria", "sexo_M",
  "cor_raca_amarela", "cor_raca_indigena", "cor_raca_nao_informado",
  "cor_raca_parda", "cor_raca_preta"
)

# =============================================================================
# FUNÇÕES AUXILIARES
# =============================================================================

# Extrai e formata os resultados de um objeto mediate()
extrair_mediacao <- function(med) {
  s <- summary(med)
  list(
    acme      = s$d.avg,        # ACME médio (efeito indireto)
    acme_lo   = s$d.avg.ci[1],
    acme_hi   = s$d.avg.ci[2],
    acme_p    = s$d.avg.p,
    ade       = s$z.avg,        # ADE médio (efeito direto)
    ade_lo    = s$z.avg.ci[1],
    ade_hi    = s$z.avg.ci[2],
    ade_p     = s$z.avg.p,
    total     = s$tau.coef,     # Efeito total
    total_lo  = s$tau.ci[1],
    total_hi  = s$tau.ci[2],
    total_p   = s$tau.p,
    prop_med  = s$n.avg,        # Proporção mediada
    prop_lo   = s$n.avg.ci[1],
    prop_hi   = s$n.avg.ci[2]
  )
}


# Gera plot de mediação comparando ACME, ADE e Total para uma cidade
plot_mediacao_cidade <- function(res, cidade_label, arquivo_saida) {
  df <- data.frame(
    componente = factor(
      c("Efeito Indireto\n(via educ. pais)", "Efeito Direto\n(renda)", "Efeito Total"),
      levels = c("Efeito Total", "Efeito Direto\n(renda)", "Efeito Indireto\n(via educ. pais)")
    ),
    est  = c(res$acme,    res$ade,    res$total),
    lo   = c(res$acme_lo, res$ade_lo, res$total_lo),
    hi   = c(res$acme_hi, res$ade_hi, res$total_hi),
    sig  = c(res$acme_p < 0.05, res$ade_p < 0.05, res$total_p < 0.05)
  )

  p <- ggplot(df, aes(x = componente, y = est,
                      color = sig, shape = sig)) +
    geom_point(size = 4) +
    geom_errorbar(aes(ymin = lo, ymax = hi), width = 0.25, linewidth = 0.9) +
    geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
    coord_flip() +
    scale_color_manual(
      values = c("TRUE" = "#2c7bb6", "FALSE" = "#d7191c"),
      labels = c("TRUE" = "p < 0,05", "FALSE" = "p ≥ 0,05"),
      name   = NULL
    ) +
    scale_shape_manual(
      values = c("TRUE" = 16, "FALSE" = 1),
      labels = c("TRUE" = "p < 0,05", "FALSE" = "p ≥ 0,05"),
      name   = NULL
    ) +
    labs(
      title    = paste("Decomposição do Efeito Causal —", cidade_label),
      subtitle = sprintf(
        "Proporção mediada: %.1f%% [%.1f%%; %.1f%%]",
        res$prop_med * 100, res$prop_lo * 100, res$prop_hi * 100
      ),
      x = NULL,
      y = "Pontos no ENEM (IC 95% bootstrap)"
    ) +
    theme_minimal(base_size = 12) +
    theme(legend.position = "bottom")

  ggsave(arquivo_saida, p, width = 8, height = 4.5, dpi = 150)
  cat("  Plot salvo:", arquivo_saida, "\n")
}


# =============================================================================
# EXECUÇÃO PRINCIPAL
# =============================================================================

resultados <- list()

for (cidade in cidades) {

  cat("\n", strrep("=", 65), "\n")
  cat(" CIDADE:", cidade$label, "| Estimand:", cidade$estimand, "\n")
  cat(strrep("=", 65), "\n")

  dados <- read.csv(cidade$arquivo)

  # Fórmula das covariáveis demográficas
  demo_str     <- paste(demograficas, collapse = " + ")
  formula_med  <- as.formula(
    paste("nivel_educacional_pais ~ tratamento +", demo_str)
  )
  formula_out  <- as.formula(
    paste("media_provas ~ tratamento + nivel_educacional_pais +", demo_str)
  )

  # Modelo do mediador: nivel_educacional_pais ~ renda + demograficas
  mod_mediador <- lm(formula_med, data = dados)

  # Modelo do desfecho: nota ~ renda + nivel_educacional_pais + demograficas
  mod_desfecho <- lm(formula_out, data = dados)

  cat("\n[Mediador] Coeficiente de tratamento sobre nivel_educacional_pais:\n")
  coef_trat <- coef(summary(mod_mediador))["tratamento", ]
  cat(sprintf("  β = %.3f | SE = %.3f | p = %.4f\n",
              coef_trat["Estimate"],
              coef_trat["Std. Error"],
              coef_trat["Pr(>|t|)"]))

  # Análise de mediação via bootstrap (sims = 2000 para ICs estáveis)
  cat("\n[Mediação] Rodando bootstrap (sims = 2000)...\n")
  med_out <- mediate(
    model.m    = mod_mediador,
    model.y    = mod_desfecho,
    treat      = "tratamento",
    mediator   = "nivel_educacional_pais",
    boot       = TRUE,
    boot.ci.type = "perc",
    sims       = 2000
  )

  res <- extrair_mediacao(med_out)

  cat(sprintf("\n  ACME (efeito indireto via educ. pais): %.2f [%.2f ; %.2f] p = %.4f\n",
              res$acme, res$acme_lo, res$acme_hi, res$acme_p))
  cat(sprintf("  ADE  (efeito direto da renda):         %.2f [%.2f ; %.2f] p = %.4f\n",
              res$ade,  res$ade_lo,  res$ade_hi,  res$ade_p))
  cat(sprintf("  Total:                                 %.2f [%.2f ; %.2f] p = %.4f\n",
              res$total, res$total_lo, res$total_hi, res$total_p))
  cat(sprintf("  Proporção mediada:                     %.1f%% [%.1f%% ; %.1f%%]\n",
              res$prop_med * 100, res$prop_lo * 100, res$prop_hi * 100))

  # Salvar plot por cidade
  arquivo_plot <- file.path(OUTPUT_DIR,
                            paste0("mediacao_", cidade$nome, ".png"))
  plot_mediacao_cidade(res, cidade$label, arquivo_plot)

  resultados[[cidade$nome]] <- c(list(label = cidade$label,
                                      estimand = cidade$estimand), res)
}

# =============================================================================
# TABELA RESUMO
# =============================================================================

cat("\n\n", strrep("=", 75), "\n")
cat(" TABELA: DECOMPOSIÇÃO CAUSAL DA MEDIAÇÃO (bootstrap, sims = 2000)\n")
cat(strrep("=", 75), "\n")
cat(sprintf(" %-14s | %-22s | %-22s | %-10s | %s\n",
            "Cidade", "ACME — indireto", "ADE — direto", "Total", "Prop. med."))
cat(" ", strrep("-", 73), "\n")

for (nome in names(resultados)) {
  r <- resultados[[nome]]
  cat(sprintf(
    " %-14s | %5.1f [%5.1f;%5.1f]%s | %5.1f [%5.1f;%5.1f]%s | %5.1f [%5.1f;%5.1f] | %.0f%% [%.0f%%;%.0f%%]\n",
    r$label,
    r$acme,  r$acme_lo,  r$acme_hi,  ifelse(r$acme_p  < 0.05, "*", " "),
    r$ade,   r$ade_lo,   r$ade_hi,   ifelse(r$ade_p   < 0.05, "*", " "),
    r$total, r$total_lo, r$total_hi,
    r$prop_med * 100, r$prop_lo * 100, r$prop_hi * 100
  ))
}

cat("\n  * p < 0,05 (bootstrap percentile CI)\n")
cat("  ACME = Average Causal Mediation Effect | ADE = Average Direct Effect\n")
cat("  Mediador: nivel_educacional_pais | Referência: cor_raca_branca\n")

# =============================================================================
# PLOT COMPARATIVO ENTRE CIDADES
# =============================================================================

df_comp <- do.call(rbind, lapply(names(resultados), function(nome) {
  r <- resultados[[nome]]
  data.frame(
    cidade     = r$label,
    componente = c("Indireto\n(via educ.)", "Direto\n(renda)"),
    est        = c(r$acme, r$ade),
    lo         = c(r$acme_lo, r$ade_lo),
    hi         = c(r$acme_hi, r$ade_hi)
  )
}))

df_comp$componente <- factor(df_comp$componente,
                              levels = c("Indireto\n(via educ.)", "Direto\n(renda)"))

p_comp <- ggplot(df_comp, aes(x = componente, y = est, color = componente)) +
  geom_point(size = 3.5) +
  geom_errorbar(aes(ymin = lo, ymax = hi), width = 0.2, linewidth = 0.9) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  facet_wrap(~cidade) +
  scale_color_manual(values = c("Indireto\n(via educ.)" = "#d7191c",
                                 "Direto\n(renda)"       = "#2c7bb6")) +
  labs(
    title    = "Decomposição do Efeito Causal da Renda — Três Cidades",
    subtitle = "ACME (efeito via educação dos pais) vs. ADE (efeito direto)\nIC 95% bootstrap percentile",
    x = NULL,
    y = "Pontos no ENEM",
    color = NULL
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

arquivo_comp <- file.path(OUTPUT_DIR, "mediacao_comparacao_cidades.png")
ggsave(arquivo_comp, p_comp, width = 11, height = 5, dpi = 150)
cat("\n  Plot comparativo salvo:", arquivo_comp, "\n")

cat("\n", strrep("=", 65), "\n")
cat(" Análise concluída. Outputs em:", OUTPUT_DIR, "\n")
cat(strrep("=", 65), "\n")
