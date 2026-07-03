# =============================================================================
# Efeito causal principal da renda no desempenho no ENEM (Fase 2 da re-análise)
#
# Mudanças vs. versão da dissertação (resposta à revisão de 2026-03-05):
#   - nivel_educacional_pais entra como CONFUNDIDOR pré-tratamento (D1/O1);
#     o antigo "Modelo B" (sem educ. pais) era OVB e foi removido.
#   - Estimador inferencial primário = AIPW duplamente robusto (WeightIt +
#     marginaleffects), com SE robustas válidas — responde a D2 (a SE de
#     Abadie-Imbens sobre PS estimado, e o bootstrap, não se aplicam ao NN
#     matching). O PSM fica como verificação de consistência.
#   - Versão corrigida para seleção/atrito via peso_selecao (IPW de completude,
#     Fase 1) — responde a O4.
#   - Efeito reportado em pontos e em desvios-padrão.
# =============================================================================

library(Matching)
library(WeightIt)
library(marginaleffects)
library(cobalt)

set.seed(123)

OUTPUT_DIR <- "robustness_outputs"

cidades <- list(
  list(nome = "Jundiai_SP",    label = "Jundiaí/SP",    arquivo = "jundiai/dataframe_mediana_jundiai.csv"),
  list(nome = "Londrina_PR",   label = "Londrina/PR",   arquivo = "londrina/dataframe_mediana_londrina.csv"),
  list(nome = "Caruaru_PE",    label = "Caruaru/PE",    arquivo = "caruaru/dataframe_mediana_caruaru.csv"),
  list(nome = "Sobral_CE",     label = "Sobral/CE",     arquivo = "sobral/dataframe_mediana_sobral.csv"),
  list(nome = "Imperatriz_MA", label = "Imperatriz/MA", arquivo = "imperatriz/dataframe_mediana_imperatriz.csv")
)

# Confundidores pré-tratamento (mediadores de recursos ficam de FORA).
covariaveis <- c(
  "faixa_etaria", "sexo_M",
  "cor_raca_amarela", "cor_raca_indigena", "cor_raca_nao_informado",
  "cor_raca_parda", "cor_raca_preta",
  "nivel_educacional_pais"
)
cov_str   <- paste(covariaveis, collapse = " + ")
f_trat    <- as.formula(paste("tratamento ~", cov_str))
f_out     <- as.formula(paste("media_provas ~ tratamento * (", cov_str, ")"))

# Robustez (revisão 2026-06-21, Overall B): tamanho do domicílio entra na
# definição do tratamento (denominador da renda per capita) e no modelo de
# completude, mas não no adjustment set primário. Aqui: AIPW com ele incluído.
covariaveis_hh <- c(covariaveis, "qtd_pessoas_moram_residencia")
cov_str_hh <- paste(covariaveis_hh, collapse = " + ")
f_trat_hh  <- as.formula(paste("tratamento ~", cov_str_hh))
f_out_hh   <- as.formula(paste("media_provas ~ tratamento * (", cov_str_hh, ")"))

# --- PSM (consistência com a dissertação): NN 1:1, ajuste de viés, ATE ---
psm_ate <- function(dados) {
  X  <- dados[, covariaveis]
  ps <- glm(f_trat, data = dados, family = binomial)$fitted.values
  m  <- Match(Y = dados$media_provas, Tr = dados$tratamento, X = ps,
              M = 1, BiasAdjust = TRUE, estimand = "ATE")
  c(est = as.numeric(m$est), se = as.numeric(m$se))
}

# --- AIPW duplamente robusto via outcome model ponderado (g-computation) ---
# w_extra: pesos adicionais (ex.: seleção). NULL = só pesos de tratamento.
# f_t / f_o: fórmulas de tratamento/desfecho (default = spec primário).
# metodo: "glm" (primário) ou "ebal" (entropy balancing — robustez: balanceia
#   as médias das covariáveis exatamente, respondendo ao desbalanceamento
#   residual do GLM-IPW em Jundiaí/Londrina detectado em 2026-07-03).
aipw_ate <- function(dados, w_extra = NULL, f_t = f_trat, f_o = f_out,
                     metodo = "glm") {
  W <- weightit(f_t, data = dados, method = metodo, estimand = "ATE")
  # Pesos como coluna nomeada: marginaleffects reavalia o modelo e precisa
  # reencontrar a variável de pesos no data frame (não no ambiente local).
  dados$.w <- if (is.null(w_extra)) W$weights else W$weights * w_extra
  fit <- lm(f_o, data = dados, weights = .w)
  cmp <- avg_comparisons(fit, variables = "tratamento",
                         vcov = "HC3", wts = ".w", newdata = dados)
  list(est = cmp$estimate, se = cmp$std.error,
       lo = cmp$conf.low, hi = cmp$conf.high, W = W)
}

resultados    <- list()
balance_tabs  <- list()  # SMDs pós-ponderação (cobalt), por cidade
diag_rows     <- list()  # ESS e overlap do propensity score, por cidade

for (cidade in cidades) {
  cat("\n", strrep("=", 65), "\n CIDADE:", cidade$label, "\n", strrep("=", 65), "\n")
  dados <- read.csv(cidade$arquivo)
  sd_y  <- sd(dados$media_provas)

  psm <- psm_ate(dados)
  cat(sprintf("  PSM (consistência):       %.2f (SE %.2f)\n", psm["est"], psm["se"]))

  a <- aipw_ate(dados)
  cat(sprintf("  AIPW (primário):          %.2f (SE %.2f) | IC [%.2f, %.2f] | %.2f DP\n",
              a$est, a$se, a$lo, a$hi, a$est / sd_y))

  asel <- aipw_ate(dados, w_extra = dados$peso_selecao)
  cat(sprintf("  AIPW + correção seleção:  %.2f (SE %.2f) | IC [%.2f, %.2f]\n",
              asel$est, asel$se, asel$lo, asel$hi))

  # Robustez: adjustment set estendido com tamanho do domicílio (Overall B).
  ahh <- aipw_ate(dados, f_t = f_trat_hh, f_o = f_out_hh)
  cat(sprintf("  AIPW + tam. domicílio:    %.2f (SE %.2f) | IC [%.2f, %.2f]\n",
              ahh$est, ahh$se, ahh$lo, ahh$hi))

  # Robustez: entropy balancing (max |SMD| = 0 por construção).
  aeb <- aipw_ate(dados, metodo = "ebal")
  cat(sprintf("  AIPW ebal (balance=0):    %.2f (SE %.2f) | IC [%.2f, %.2f]\n",
              aeb$est, aeb$se, aeb$lo, aeb$hi))

  # Love plot do balanceamento (ponderação de tratamento)
  p <- love.plot(a$W, stats = "mean.diffs", abs = TRUE, thresholds = c(m = 0.1),
                 title = paste("Covariate balance —", cidade$label))
  ggplot2::ggsave(file.path(OUTPUT_DIR, paste0("balance_", cidade$nome, ".png")),
                  p, width = 8, height = 5, dpi = 150)

  # Diagnósticos numéricos da ponderação: SMD pós-weighting, ESS, overlap do PS.
  bal <- bal.tab(a$W, abs = TRUE)$Balance
  balance_tabs[[cidade$nome]] <- data.frame(
    cidade = cidade$label, covariavel = rownames(bal), smd_pos = bal$Diff.Adj
  )
  ess    <- summary(a$W)$effective.sample.size
  ess_eb <- summary(aeb$W)$effective.sample.size
  ps  <- a$W$ps
  diag_rows[[cidade$nome]] <- data.frame(
    cidade = cidade$label,
    n_control = sum(dados$tratamento == 0), n_treated = sum(dados$tratamento == 1),
    ess_control = ess["Weighted", "Control"], ess_treated = ess["Weighted", "Treated"],
    ess_eb_control = ess_eb["Weighted", "Control"],
    ess_eb_treated = ess_eb["Weighted", "Treated"],
    ps_min = min(ps), ps_max = max(ps)
  )

  resultados[[cidade$nome]] <- list(
    label = cidade$label, sd_y = sd_y,
    psm_est = psm["est"], psm_se = psm["se"],
    aipw_est = a$est, aipw_se = a$se, aipw_lo = a$lo, aipw_hi = a$hi,
    sel_est = asel$est, sel_se = asel$se, sel_lo = asel$lo, sel_hi = asel$hi,
    hh_est = ahh$est, hh_se = ahh$se, hh_lo = ahh$lo, hh_hi = ahh$hi,
    eb_est = aeb$est, eb_se = aeb$se, eb_lo = aeb$lo, eb_hi = aeb$hi
  )
}

# =============================================================================
# TABELA RESUMO
# =============================================================================
cat("\n\n", strrep("=", 95), "\n EFEITO CAUSAL DA RENDA (ATE) — pontos no ENEM\n", strrep("=", 95), "\n")
cat(sprintf(" %-14s | %-16s | %-22s | %-7s | %-22s\n",
            "Cidade", "PSM (consist.)", "AIPW (primário)", "DP", "AIPW + seleção"))
cat(" ", strrep("-", 93), "\n")
for (nome in names(resultados)) {
  r <- resultados[[nome]]
  cat(sprintf(" %-14s | %6.2f (%.2f)    | %6.2f [%.2f, %.2f]   | %5.2f  | %6.2f [%.2f, %.2f]\n",
              r$label, r$psm_est, r$psm_se,
              r$aipw_est, r$aipw_lo, r$aipw_hi, r$aipw_est / r$sd_y,
              r$sel_est, r$sel_lo, r$sel_hi))
}
cat("\n  AIPW = estimador primário (SE HC3). PSM = verificação de consistência.\n")
cat("  DP = efeito AIPW / desvio-padrão da nota na cidade.\n")
cat("  Love plots salvos em", OUTPUT_DIR, "(balance_*.png)\n")

# =============================================================================
# EXPORTS PARA O MANUSCRITO (robustness_outputs/*.csv)
# =============================================================================
resumo_df <- do.call(rbind, lapply(resultados, function(r) data.frame(
  cidade = r$label, sd_y = r$sd_y,
  psm = r$psm_est, psm_se = r$psm_se,
  aipw = r$aipw_est, aipw_lo = r$aipw_lo, aipw_hi = r$aipw_hi,
  aipw_sel = r$sel_est, sel_lo = r$sel_lo, sel_hi = r$sel_hi,
  aipw_hh = r$hh_est, hh_lo = r$hh_lo, hh_hi = r$hh_hi,
  aipw_ebal = r$eb_est, eb_lo = r$eb_lo, eb_hi = r$eb_hi
)))
write.csv(resumo_df, file.path(OUTPUT_DIR, "main_effect_summary.csv"), row.names = FALSE)
write.csv(do.call(rbind, balance_tabs),
          file.path(OUTPUT_DIR, "balance_weighting_smd.csv"), row.names = FALSE)
write.csv(do.call(rbind, diag_rows),
          file.path(OUTPUT_DIR, "weighting_diagnostics.csv"), row.names = FALSE)
cat("  CSVs: main_effect_summary, balance_weighting_smd, weighting_diagnostics\n")
