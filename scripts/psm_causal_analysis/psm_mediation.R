# =============================================================================
# Mediação formal (Imai et al., 2010) — Fase 3 da re-análise
#
# Mecanismo testado: renda -> RECURSOS MATERIAIS -> desempenho no ENEM.
# Mediador = total_bens_residenciais (bens domésticos), genuinamente a JUSANTE
# da renda — corrige o ponto O1/D1 da revisão (escolaridade dos pais é
# pré-tratamento, logo confundidor, não mediador).
#
#   - ACME: efeito indireto da renda via recursos materiais
#   - ADE : efeito direto da renda, não mediado por recursos
#
# nivel_educacional_pais entra como CONFUNDIDOR nos dois modelos.
# Premissa SI-2 (ignorabilidade do mediador) permanece a mais forte — ver
# psm_mediation_robustness.R (medsens).
# =============================================================================

library(mediation)
library(ggplot2)

set.seed(123)

OUTPUT_DIR <- "robustness_outputs"

MEDIADOR  <- "total_bens_residenciais"
MED_LABEL <- "assets"   # rótulo curto para gráficos (mecanismo de recursos)

cidades <- list(
  list(nome = "Jundiai_SP",    label = "Jundiaí/SP",    arquivo = "jundiai/dataframe_mediana_jundiai.csv"),
  list(nome = "Londrina_PR",   label = "Londrina/PR",   arquivo = "londrina/dataframe_mediana_londrina.csv"),
  list(nome = "Caruaru_PE",    label = "Caruaru/PE",    arquivo = "caruaru/dataframe_mediana_caruaru.csv"),
  list(nome = "Sobral_CE",     label = "Sobral/CE",     arquivo = "sobral/dataframe_mediana_sobral.csv"),
  list(nome = "Imperatriz_MA", label = "Imperatriz/MA", arquivo = "imperatriz/dataframe_mediana_imperatriz.csv")
)

# Confundidores pré-tratamento (inclui escolaridade dos pais).
confundidores <- c(
  "faixa_etaria", "sexo_M",
  "cor_raca_amarela", "cor_raca_indigena", "cor_raca_nao_informado",
  "cor_raca_parda", "cor_raca_preta",
  "nivel_educacional_pais"
)
conf_str    <- paste(confundidores, collapse = " + ")
formula_med <- as.formula(paste(MEDIADOR, "~ tratamento +", conf_str))
formula_out <- as.formula(paste("media_provas ~ tratamento +", MEDIADOR, "+", conf_str))

# Extrai e formata os resultados de um objeto mediate()
extrair_mediacao <- function(med) {
  s <- summary(med)
  list(
    acme = s$d.avg, acme_lo = s$d.avg.ci[1], acme_hi = s$d.avg.ci[2], acme_p = s$d.avg.p,
    ade  = s$z.avg, ade_lo  = s$z.avg.ci[1], ade_hi  = s$z.avg.ci[2], ade_p  = s$z.avg.p,
    total = s$tau.coef, total_lo = s$tau.ci[1], total_hi = s$tau.ci[2], total_p = s$tau.p,
    prop_med = s$n.avg, prop_lo = s$n.avg.ci[1], prop_hi = s$n.avg.ci[2]
  )
}

# Plot de mediação (ACME, ADE, Total) para uma cidade
plot_mediacao_cidade <- function(res, cidade_label, arquivo_saida) {
  df <- data.frame(
    componente = factor(
      c(paste0("Indirect\n(via ", MED_LABEL, ")"), "Direct\n(income)", "Total Effect"),
      levels = c("Total Effect", "Direct\n(income)", paste0("Indirect\n(via ", MED_LABEL, ")"))
    ),
    est = c(res$acme, res$ade, res$total),
    lo  = c(res$acme_lo, res$ade_lo, res$total_lo),
    hi  = c(res$acme_hi, res$ade_hi, res$total_hi),
    sig = c(res$acme_p < 0.05, res$ade_p < 0.05, res$total_p < 0.05)
  )
  p <- ggplot(df, aes(x = componente, y = est, color = sig, shape = sig)) +
    geom_point(size = 4) +
    geom_errorbar(aes(ymin = lo, ymax = hi), width = 0.25, linewidth = 0.9) +
    geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
    coord_flip() +
    scale_color_manual(values = c("TRUE" = "#2c7bb6", "FALSE" = "#d7191c"),
                       labels = c("TRUE" = "p < 0.05", "FALSE" = "p ≥ 0.05"), name = NULL) +
    scale_shape_manual(values = c("TRUE" = 16, "FALSE" = 1),
                       labels = c("TRUE" = "p < 0.05", "FALSE" = "p ≥ 0.05"), name = NULL) +
    labs(title = paste("Causal Effect Decomposition —", cidade_label),
         subtitle = sprintf("Mediated proportion: %.1f%% [%.1f%%; %.1f%%]",
                            res$prop_med * 100, res$prop_lo * 100, res$prop_hi * 100),
         x = NULL, y = "ENEM Score (95% bootstrap CI)") +
    theme_minimal(base_size = 12) + theme(legend.position = "bottom")
  ggsave(arquivo_saida, p, width = 8, height = 4.5, dpi = 150)
  cat("  Plot salvo:", arquivo_saida, "\n")
}

# =============================================================================
# EXECUÇÃO PRINCIPAL
# =============================================================================
resultados <- list()

for (cidade in cidades) {
  cat("\n", strrep("=", 65), "\n CIDADE:", cidade$label, "\n", strrep("=", 65), "\n")
  dados <- read.csv(cidade$arquivo)

  mod_mediador <- lm(formula_med, data = dados)
  mod_desfecho <- lm(formula_out, data = dados)

  cat(sprintf("\n[Mediador] Coef. de tratamento sobre %s:\n", MEDIADOR))
  ct <- coef(summary(mod_mediador))["tratamento", ]
  cat(sprintf("  β = %.3f | SE = %.3f | p = %.4f\n", ct["Estimate"], ct["Std. Error"], ct["Pr(>|t|)"]))

  cat("\n[Mediação] Bootstrap (sims = 2000)...\n")
  med_out <- mediate(model.m = mod_mediador, model.y = mod_desfecho,
                     treat = "tratamento", mediator = MEDIADOR,
                     boot = TRUE, boot.ci.type = "perc", sims = 2000)
  res <- extrair_mediacao(med_out)

  cat(sprintf("  ACME (via %s): %.2f [%.2f ; %.2f] p = %.4f\n",
              MEDIADOR, res$acme, res$acme_lo, res$acme_hi, res$acme_p))
  cat(sprintf("  ADE  (direto):  %.2f [%.2f ; %.2f] p = %.4f\n",
              res$ade, res$ade_lo, res$ade_hi, res$ade_p))
  cat(sprintf("  Total:          %.2f [%.2f ; %.2f]\n", res$total, res$total_lo, res$total_hi))
  cat(sprintf("  Prop. mediada:  %.1f%% [%.1f%% ; %.1f%%]\n",
              res$prop_med * 100, res$prop_lo * 100, res$prop_hi * 100))

  plot_mediacao_cidade(res, cidade$label,
                       file.path(OUTPUT_DIR, paste0("mediacao_", cidade$nome, ".png")))
  resultados[[cidade$nome]] <- c(list(label = cidade$label), res)
}

# =============================================================================
# TABELA RESUMO
# =============================================================================
cat("\n\n", strrep("=", 75), "\n DECOMPOSIÇÃO DA MEDIAÇÃO (mediador =", MEDIADOR, ")\n", strrep("=", 75), "\n")
cat(sprintf(" %-14s | %-22s | %-22s | %-10s | %s\n",
            "Cidade", "ACME — indireto", "ADE — direto", "Total", "Prop. med."))
cat(" ", strrep("-", 73), "\n")
for (nome in names(resultados)) {
  r <- resultados[[nome]]
  cat(sprintf(" %-14s | %5.1f [%5.1f;%5.1f]%s | %5.1f [%5.1f;%5.1f]%s | %5.1f [%5.1f;%5.1f] | %.0f%% [%.0f%%;%.0f%%]\n",
              r$label,
              r$acme, r$acme_lo, r$acme_hi, ifelse(r$acme_p < 0.05, "*", " "),
              r$ade, r$ade_lo, r$ade_hi, ifelse(r$ade_p < 0.05, "*", " "),
              r$total, r$total_lo, r$total_hi,
              r$prop_med * 100, r$prop_lo * 100, r$prop_hi * 100))
}
cat("\n  * p < 0,05 (bootstrap percentile) | Confundidores incluem escolaridade dos pais\n")

# =============================================================================
# PLOT COMPARATIVO ENTRE CIDADES
# =============================================================================
df_comp <- do.call(rbind, lapply(names(resultados), function(nome) {
  r <- resultados[[nome]]
  data.frame(cidade = r$label,
             componente = c(paste0("Indirect\n(via ", MED_LABEL, ")"), "Direct\n(income)"),
             est = c(r$acme, r$ade), lo = c(r$acme_lo, r$ade_lo), hi = c(r$acme_hi, r$ade_hi))
}))
df_comp$componente <- factor(df_comp$componente,
                             levels = c(paste0("Indirect\n(via ", MED_LABEL, ")"), "Direct\n(income)"))

p_comp <- ggplot(df_comp, aes(x = componente, y = est, color = componente)) +
  geom_point(size = 3.5) +
  geom_errorbar(aes(ymin = lo, ymax = hi), width = 0.2, linewidth = 0.9) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  facet_wrap(~cidade) +
  scale_color_manual(values = setNames(c("#d7191c", "#2c7bb6"),
                     c(paste0("Indirect\n(via ", MED_LABEL, ")"), "Direct\n(income)"))) +
  labs(title = "Causal Decomposition of Income Effect — Five Municipalities",
       subtitle = "ACME (via material assets) vs. ADE (direct)\n95% bootstrap percentile CI",
       x = NULL, y = "ENEM Score (points)", color = NULL) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom")

ggsave(file.path(OUTPUT_DIR, "mediacao_comparacao_cidades.png"), p_comp, width = 11, height = 5, dpi = 150)
cat("\n  Plot comparativo salvo. Análise concluída.\n")
