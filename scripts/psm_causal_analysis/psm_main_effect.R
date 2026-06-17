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
aipw_ate <- function(dados, w_extra = NULL) {
  W <- weightit(f_trat, data = dados, method = "glm", estimand = "ATE")
  # Pesos como coluna nomeada: marginaleffects reavalia o modelo e precisa
  # reencontrar a variável de pesos no data frame (não no ambiente local).
  dados$.w <- if (is.null(w_extra)) W$weights else W$weights * w_extra
  fit <- lm(f_out, data = dados, weights = .w)
  cmp <- avg_comparisons(fit, variables = "tratamento",
                         vcov = "HC3", wts = ".w", newdata = dados)
  list(est = cmp$estimate, se = cmp$std.error,
       lo = cmp$conf.low, hi = cmp$conf.high, W = W)
}

resultados <- list()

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

  # Love plot do balanceamento (ponderação de tratamento)
  p <- love.plot(a$W, stats = "mean.diffs", abs = TRUE, thresholds = c(m = 0.1),
                 title = paste("Covariate balance —", cidade$label))
  ggplot2::ggsave(file.path(OUTPUT_DIR, paste0("balance_", cidade$nome, ".png")),
                  p, width = 8, height = 5, dpi = 150)

  resultados[[cidade$nome]] <- list(
    label = cidade$label, sd_y = sd_y,
    psm_est = psm["est"], psm_se = psm["se"],
    aipw_est = a$est, aipw_se = a$se, aipw_lo = a$lo, aipw_hi = a$hi,
    sel_est = asel$est, sel_se = asel$se, sel_lo = asel$lo, sel_hi = asel$hi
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
