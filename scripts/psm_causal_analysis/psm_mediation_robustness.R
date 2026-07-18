# =============================================================================
# PSM: Robustez da Análise de Mediação
#
# Duas análises complementares a psm_mediation.R:
#
#   PARTE 1 — Sensibilidade da mediação (medsens)
#     Quanto a premissa de sequential ignorability pode ser violada antes
#     que o ACME deixe de ser significativo?
#     Métrica: ρ_crítico — correlação entre resíduos dos dois modelos.
#
#   PARTE 2 — Robustez ao limiar de tratamento
#     O ACME e a proporção mediada se mantêm estáveis quando usamos Q1
#     ou Q3 em vez da mediana para definir "alta renda"?
#
# Nota técnica: mediate() e medsens() precisam acessar os objetos lm e as
# fórmulas no ambiente de chamada (parent frame). Por isso, os modelos
# são ajustados no loop principal, não dentro de funções auxiliares.
#
# Referência: Imai, Keele & Tingley (2010). A general approach to causal
#   mediation analysis. Psychological Methods, 15(4), 309-334.
# =============================================================================

library(mediation)
library(ggplot2)

set.seed(123)

OUTPUT_DIR <- "robustness_outputs"

MEDIADOR <- "total_bens_residenciais"

# Confundidores pré-tratamento (inclui escolaridade dos pais — agora confundidor).
confundidores <- c(
  "faixa_etaria", "sexo_M",
  "cor_raca_amarela", "cor_raca_indigena", "cor_raca_nao_informado",
  "cor_raca_parda", "cor_raca_preta",
  "nivel_educacional_pais"
)
conf_str    <- paste(confundidores, collapse = " + ")
formula_med <- as.formula(paste(MEDIADOR, "~ tratamento +", conf_str))
formula_out <- as.formula(paste("media_provas ~ tratamento +", MEDIADOR, "+", conf_str))

cidades <- list(
  list(nome = "Jundiai_SP",    label = "Jundiaí/SP",    slug = "jundiai"),
  list(nome = "Londrina_PR",   label = "Londrina/PR",   slug = "londrina"),
  list(nome = "Caruaru_PE",    label = "Caruaru/PE",    slug = "caruaru"),
  list(nome = "Sobral_CE",     label = "Sobral/CE",     slug = "sobral"),
  list(nome = "Imperatriz_MA", label = "Imperatriz/MA", slug = "imperatriz")
)

limiares <- list(
  list(nome = "mediana", label = "Median"),
  list(nome = "q1",      label = "Q1 (25%)"),
  list(nome = "q3",      label = "Q3 (75%)")
)

# Extrai resumo numérico de um objeto mediate()
extrair_res <- function(med_obj) {
  s <- summary(med_obj)
  list(
    acme     = s$d.avg,
    acme_lo  = s$d.avg.ci[1],
    acme_hi  = s$d.avg.ci[2],
    acme_p   = s$d.avg.p,
    ade      = s$z.avg,
    ade_lo   = s$z.avg.ci[1],
    ade_hi   = s$z.avg.ci[2],
    ade_p    = s$z.avg.p,
    total    = s$tau.coef,
    total_lo = s$tau.ci[1],
    total_hi = s$tau.ci[2],
    prop_med = s$n.avg,
    prop_lo  = s$n.avg.ci[1],
    prop_hi  = s$n.avg.ci[2]
  )
}

# =============================================================================
# PARTE 1: SENSIBILIDADE DA MEDIAÇÃO (medsens)
# =============================================================================
#
# ρ = correlação entre resíduos do modelo do mediador e do desfecho.
# ρ = 0 → premissa plenamente satisfeita.
# ρ_crítico → valor a partir do qual o ACME cruzaria zero.
#
# Benchmarks:
#   |ρ_crítico| < 0,20 → resultado frágil
#   0,20–0,45          → moderadamente robusto
#   > 0,45             → robusto
# =============================================================================

cat("\n", strrep("=", 65), "\n")
cat(" PARTE 1: SENSIBILIDADE DA MEDIAÇÃO (medsens)\n")
cat(strrep("=", 65), "\n")

resultados_sens <- list()

for (cidade in cidades) {

  cat("\n ---", cidade$label, "---\n")
  arquivo <- paste0(cidade$slug, "/dataframe_mediana_", cidade$slug, ".csv")
  dados   <- read.csv(arquivo)

  # Ajustar modelos no ambiente principal (necessário para medsens)
  mod_med <- lm(formula_med, data = dados)
  mod_out <- lm(formula_out, data = dados)

  cat("  Rodando mediação base (sims = 1000)...\n")
  med_obj <- mediate(
    model.m      = mod_med,
    model.y      = mod_out,
    treat        = "tratamento",
    mediator     = MEDIADOR,
    boot         = TRUE,
    boot.ci.type = "perc",
    sims         = 1000
  )

  cat("  Rodando medsens (rho de -0.9 a 0.9, sims = 500)...\n")
  sens_obj <- medsens(
    med_obj,
    rho.by      = 0.05,
    effect.type = "indirect",
    sims        = 500
  )

  # ρ_crítico: maior rho onde ACME médio ainda é positivo
  acme_med  <- (sens_obj$d0 + sens_obj$d1) / 2
  positivos <- sens_obj$rho[acme_med > 0]
  rho_crit  <- if (length(positivos) > 0) max(positivos) else 0

  acme_base <- extrair_res(med_obj)$acme

  cat(sprintf("  ACME (mediana): %.2f pts\n", acme_base))
  cat(sprintf("  ρ_crítico:      %.2f\n", rho_crit))

  robustez <- if (abs(rho_crit) > 0.45) "Robusto" else
              if (abs(rho_crit) > 0.20) "Moderado" else "Frágil"
  cat(sprintf("  Robustez:       %s\n", robustez))

  # Plot medsens
  arquivo_plot <- file.path(
    OUTPUT_DIR, paste0("medsens_", cidade$nome, ".png")
  )
  png(arquivo_plot, width = 800, height = 500, res = 110)
  plot(
    sens_obj,
    main = paste("Mediation Sensitivity —", cidade$label),
    xlab = expression(rho ~ "(residual correlation)"),
    ylab = "Estimated ACME (ENEM points)"
  )
  abline(h = 0, col = "red", lty = 2, lwd = 1.5)
  dev.off()
  cat("  Plot salvo:", arquivo_plot, "\n")

  resultados_sens[[cidade$nome]] <- list(
    label    = cidade$label,
    acme     = acme_base,
    rho_crit = rho_crit,
    robustez = robustez
  )
}

cat("\n\n", strrep("=", 65), "\n")
cat(" TABELA 1: SENSIBILIDADE DA MEDIAÇÃO (medsens)\n")
cat(strrep("=", 65), "\n")
cat(sprintf(" %-14s | %-12s | %-12s | %s\n",
            "Cidade", "ACME (pts)", "ρ_crítico", "Robustez"))
cat(" ", strrep("-", 63), "\n")

for (nome in names(resultados_sens)) {
  r <- resultados_sens[[nome]]
  cat(sprintf(" %-14s | %12.2f | %12.2f | %s\n",
              r$label, r$acme, r$rho_crit, r$robustez))
}

cat("\n  ρ_crítico: correlação máxima entre erros antes de ACME cruzar zero\n")
cat("  Benchmarks: < 0,20 frágil | 0,20–0,45 moderado | > 0,45 robusto\n")

# =============================================================================
# PARTE 2: ROBUSTEZ AO LIMIAR DE TRATAMENTO
# =============================================================================

cat("\n\n", strrep("=", 65), "\n")
cat(" PARTE 2: ROBUSTEZ AO LIMIAR DE TRATAMENTO\n")
cat(strrep("=", 65), "\n")

resultados_limiar <- list()

for (cidade in cidades) {
  for (limiar in limiares) {

    arquivo <- paste0(
      cidade$slug, "/dataframe_", limiar$nome, "_", cidade$slug, ".csv"
    )
    if (!file.exists(arquivo)) {
      cat("  [AVISO] Não encontrado:", arquivo, "\n")
      next
    }

    dados     <- read.csv(arquivo)
    n_trat    <- sum(dados$tratamento)
    prop_trat <- n_trat / nrow(dados) * 100

    cat(sprintf("\n  %s | %s — N=%d | Tratados: %.1f%%\n",
                cidade$label, limiar$label, nrow(dados), prop_trat))

    if (prop_trat < 10 | prop_trat > 90) {
      cat("  [AVISO] Proporção extrema — limiar desequilibrado. Pulando.\n")
      next
    }

    # Modelos ajustados no ambiente do loop (necessário para mediate)
    mod_med <- lm(formula_med, data = dados)
    mod_out <- lm(formula_out, data = dados)

    med_obj <- mediate(
      model.m      = mod_med,
      model.y      = mod_out,
      treat        = "tratamento",
      mediator     = MEDIADOR,
      boot         = TRUE,
      boot.ci.type = "perc",
      sims         = 1000
    )

    res <- extrair_res(med_obj)

    cat(sprintf(
      "  ACME: %.1f [%.1f;%.1f] | ADE: %.1f [%.1f;%.1f] | Prop: %.0f%% [%.0f%%;%.0f%%]\n",
      res$acme, res$acme_lo, res$acme_hi,
      res$ade,  res$ade_lo,  res$ade_hi,
      res$prop_med * 100, res$prop_lo * 100, res$prop_hi * 100
    ))

    chave <- paste(cidade$nome, limiar$nome, sep = "_")
    resultados_limiar[[chave]] <- list(
      cidade   = cidade$label,
      limiar   = limiar$label,
      acme     = res$acme,
      acme_lo  = res$acme_lo,
      acme_hi  = res$acme_hi,
      ade      = res$ade,
      ade_lo   = res$ade_lo,
      ade_hi   = res$ade_hi,
      total    = res$total,
      prop_med = res$prop_med * 100,
      prop_lo  = res$prop_lo * 100,
      prop_hi  = res$prop_hi * 100
    )
  }
}

cat("\n\n", strrep("=", 75), "\n")
cat(" TABELA 2: ROBUSTEZ AO LIMIAR — DECOMPOSIÇÃO CAUSAL\n")
cat(strrep("=", 75), "\n")
cat(sprintf(" %-14s | %-10s | %-17s | %-17s | %s\n",
            "Cidade", "Limiar", "ACME (indireto)", "ADE (direto)", "Prop. med."))
cat(" ", strrep("-", 73), "\n")

for (chave in names(resultados_limiar)) {
  r <- resultados_limiar[[chave]]
  cat(sprintf(
    " %-14s | %-10s | %5.1f [%5.1f;%5.1f] | %5.1f [%5.1f;%5.1f] | %.0f%% [%.0f%%;%.0f%%]\n",
    r$cidade, r$limiar,
    r$acme, r$acme_lo, r$acme_hi,
    r$ade,  r$ade_lo,  r$ade_hi,
    r$prop_med, r$prop_lo, r$prop_hi
  ))
}

# =============================================================================
# PLOTS: estabilidade entre limiares
# =============================================================================

if (length(resultados_limiar) > 0) {

  df_limiar <- do.call(rbind, lapply(names(resultados_limiar), function(k) {
    r <- resultados_limiar[[k]]
    data.frame(
      cidade   = r$cidade,
      limiar   = factor(r$limiar,
                        levels = c("Q1 (25%)", "Median", "Q3 (75%)")),
      prop_med = r$prop_med,
      prop_lo  = r$prop_lo,
      prop_hi  = r$prop_hi,
      acme     = r$acme,
      acme_lo  = r$acme_lo,
      acme_hi  = r$acme_hi
    )
  }))

  p_prop <- ggplot(df_limiar, aes(x = limiar, y = prop_med, group = cidade)) +
    geom_line(color = "gray60", linewidth = 0.7) +
    geom_point(size = 3.5, color = "#2c7bb6") +
    geom_errorbar(aes(ymin = prop_lo, ymax = prop_hi),
                  width = 0.15, linewidth = 0.8, color = "#2c7bb6") +
    facet_wrap(~cidade) +
    labs(
      title    = "Mediated Proportion by Treatment Threshold",
      subtitle = "Robustness of ACME/Total decomposition to the 'high income' definition\n95% bootstrap percentile CI",
      x = "Treatment threshold",
      y = "Mediated proportion (%)"
    ) +
    theme_minimal(base_size = 12)

  ggsave(file.path(OUTPUT_DIR, "limiar_proporcao_mediada.png"),
         p_prop, width = 11, height = 5, dpi = 150)

  p_acme <- ggplot(df_limiar, aes(x = limiar, y = acme, group = cidade)) +
    geom_line(color = "gray60", linewidth = 0.7) +
    geom_point(size = 3.5, color = "#d7191c") +
    geom_errorbar(aes(ymin = acme_lo, ymax = acme_hi),
                  width = 0.15, linewidth = 0.8, color = "#d7191c") +
    geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
    facet_wrap(~cidade) +
    labs(
      title    = "ACME (Indirect Effect via Parental Education) by Threshold",
      subtitle = "Robustness to treatment definition | 95% bootstrap percentile CI",
      x = "Treatment threshold",
      y = "ACME (ENEM points)"
    ) +
    theme_minimal(base_size = 12)

  ggsave(file.path(OUTPUT_DIR, "limiar_acme.png"),
         p_acme, width = 11, height = 5, dpi = 150)

  cat("\n  Plots salvos em:", OUTPUT_DIR, "\n")
}

cat("\n", strrep("=", 65), "\n")
cat(" Análise concluída. Outputs em:", OUTPUT_DIR, "\n")
cat(strrep("=", 65), "\n")
