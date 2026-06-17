# =============================================================================
# Sensibilidade a confundimento não observado (Fase 4 da re-análise)
#
#   1. sensemakr (Cinelli & Hazlett, 2020) — PRIMÁRIO. Robustness value e
#      benchmarking contra a escolaridade dos pais (o confundidor observado mais
#      forte). Opera sobre regressão OLS — imune ao problema de matching com
#      reposição que invalidava o Rosenbaum anterior (ponto D3 da revisão).
#
#   2. Rosenbaum bounds SEM reposição (psens) — SECUNDÁRIO. Re-pareia 1:1 sem
#      reposição (pares independentes, premissa do teste de Wilcoxon satisfeita),
#      reconfere o balanceamento e calcula Γ crítico.
# =============================================================================

library(Matching)
library(rbounds)
library(cobalt)
library(sensemakr)

set.seed(123)

OUTPUT_DIR <- "robustness_outputs"

cidades <- list(
  list(nome = "Jundiai_SP",    label = "Jundiaí/SP",    arquivo = "jundiai/dataframe_mediana_jundiai.csv"),
  list(nome = "Londrina_PR",   label = "Londrina/PR",   arquivo = "londrina/dataframe_mediana_londrina.csv"),
  list(nome = "Caruaru_PE",    label = "Caruaru/PE",    arquivo = "caruaru/dataframe_mediana_caruaru.csv"),
  list(nome = "Sobral_CE",     label = "Sobral/CE",     arquivo = "sobral/dataframe_mediana_sobral.csv"),
  list(nome = "Imperatriz_MA", label = "Imperatriz/MA", arquivo = "imperatriz/dataframe_mediana_imperatriz.csv")
)

covariaveis <- c(
  "faixa_etaria", "sexo_M",
  "cor_raca_amarela", "cor_raca_indigena", "cor_raca_nao_informado",
  "cor_raca_parda", "cor_raca_preta",
  "nivel_educacional_pais"
)
cov_str <- paste(covariaveis, collapse = " + ")
f_out   <- as.formula(paste("media_provas ~ tratamento +", cov_str))
f_trat  <- as.formula(paste("tratamento ~", cov_str))

# Γ crítico: último Gamma onde o upper bound ainda é < 0.05
gamma_critico <- function(rb) {
  b <- as.data.frame(rb$bounds)
  sig <- b[b[[3]] < 0.05, ]
  if (nrow(sig) == 0) return(NA)
  max(sig[[1]])
}

resultados <- list()

for (cidade in cidades) {
  cat("\n", strrep("=", 65), "\n CIDADE:", cidade$label, "\n", strrep("=", 65), "\n")
  dados <- read.csv(cidade$arquivo)

  # --- 1. sensemakr (primário) ---
  modelo <- lm(f_out, data = dados)
  s <- sensemakr(modelo, treatment = "tratamento",
                 benchmark_covariates = "nivel_educacional_pais", kd = 1:3)
  ss  <- s$sensitivity_stats
  est <- ss$estimate
  rvq  <- ss$rv_q       # confundimento p/ levar estimativa a 0
  rvqa <- ss$rv_qa      # confundimento p/ tornar não-significativo (alpha=0.05)
  bd  <- s$bounds       # estimativa ajustada se confundidor for 1x/2x/3x educ. pais

  cat(sprintf("  OLS est: %.2f | RV(q=1): %.1f%% | RV(q=1,α=.05): %.1f%%\n",
              est, rvq * 100, rvqa * 100))
  cat("  Estimativa ajustada se confundidor oculto for k× a educação dos pais:\n")
  for (i in seq_len(nrow(bd))) {
    cat(sprintf("    %-24s -> %.2f pts [%.2f, %.2f]\n", bd$bound_label[i],
                bd$adjusted_estimate[i], bd$adjusted_lower_CI[i], bd$adjusted_upper_CI[i]))
  }

  png(file.path(OUTPUT_DIR, paste0("sensemakr_", cidade$nome, ".png")),
      width = 800, height = 600, res = 110)
  plot(s)
  title(main = paste("Sensitivity contour —", cidade$label), line = 2.5)
  dev.off()

  # --- 2. Rosenbaum SEM reposição (secundário) ---
  ps <- glm(f_trat, data = dados, family = binomial)$fitted.values
  m  <- Match(Y = dados$media_provas, Tr = dados$tratamento, X = ps,
             M = 1, replace = FALSE, ties = FALSE, estimand = "ATT")
  bal <- bal.tab(m, formula = f_trat, data = dados, un = FALSE)
  smd_max <- max(abs(bal$Balance$Diff.Adj), na.rm = TRUE)

  rb <- psens(dados$media_provas[m$index.treated],
              dados$media_provas[m$index.control],
              Gamma = 3, GammaInc = 0.05)
  gc <- gamma_critico(rb)
  cat(sprintf("  Rosenbaum (sem reposição): Γ crítico = %.2f | SMD máx pós-match = %.3f | n pares = %d\n",
              gc, smd_max, length(m$index.treated)))

  resultados[[cidade$nome]] <- list(
    label = cidade$label, est = est, rvq = rvq, rvqa = rvqa,
    adj1 = bd$adjusted_estimate[1], gc = gc, smd_max = smd_max
  )
}

# =============================================================================
# TABELA RESUMO
# =============================================================================
cat("\n\n", strrep("=", 90), "\n SENSIBILIDADE A CONFUNDIMENTO NÃO OBSERVADO\n", strrep("=", 90), "\n")
cat(sprintf(" %-14s | %-8s | %-10s | %-12s | %-16s | %-10s | %s\n",
            "Cidade", "OLS est", "RV(q=1)", "RV(α=.05)", "Aj. @1x educ.pais", "Rosenbaum Γ", "SMD máx"))
cat(" ", strrep("-", 88), "\n")
for (nome in names(resultados)) {
  r <- resultados[[nome]]
  cat(sprintf(" %-14s | %7.2f  | %8.1f%% | %10.1f%% | %14.2f   | %9.2f   | %.3f\n",
              r$label, r$est, r$rvq * 100, r$rvqa * 100, r$adj1, r$gc, r$smd_max))
}
cat("\n  RV(q=1): % de variância (tratamento e desfecho) que um confundidor precisaria explicar p/ zerar o efeito.\n")
cat("  Aj. @1x educ.pais: estimativa se confundidor oculto for tão forte quanto a escolaridade dos pais (2x já inverte o sinal).\n")
cat("  Rosenbaum Γ: pares SEM reposição (teste de Wilcoxon válido). SMD máx: balanceamento pós-match.\n")
cat("  Contour plots: sensemakr_*.png\n")
