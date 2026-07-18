# =============================================================================
# Sensibilidade a confundimento não-observado sobre a regressão PONDERADA
#
# Resposta à revisão de 2026-07-03 (Overall 3): a Tabela 5 roda sensemakr no
# benchmark OLS não-ponderado; o revisor nota que os RVs não se transferem
# formalmente ao estimando ponderado — especialmente porque o GLM-IPW deixa
# desbalanceamento residual em Jundiaí/Londrina (Table S5).
#
# Aqui: mesma análise sensemakr, mas sobre a regressão de desfecho ponderada
# por ENTROPY BALANCING (balanceamento exato de médias por construção; ver
# psm_main_effect.R). Se os RVs e o benchmark 1x educ_pais forem próximos aos
# do OLS, a conclusão de fragilidade vale também para o estimando ponderado.
#
# Modelo: media_provas ~ tratamento + confundidores, WLS com pesos ebal (ATE),
# espelhando a estrutura da Tabela 5 (sem interações — sensemakr precisa de um
# coeficiente único de tratamento).
# =============================================================================

library(WeightIt)
library(sensemakr)

set.seed(123)

OUTPUT_DIR <- "robustness_outputs"

covariaveis <- c(
  "faixa_etaria", "sexo_M",
  "cor_raca_amarela", "cor_raca_indigena", "cor_raca_nao_informado",
  "cor_raca_parda", "cor_raca_preta",
  "nivel_educacional_pais"
)
cov_str <- paste(covariaveis, collapse = " + ")
f_trat  <- as.formula(paste("tratamento ~", cov_str))
f_out   <- as.formula(paste("media_provas ~ tratamento +", cov_str))

cidades <- list(
  list(nome = "Jundiai_SP",    label = "Jundiaí/SP",    arquivo = "jundiai/dataframe_mediana_jundiai.csv"),
  list(nome = "Londrina_PR",   label = "Londrina/PR",   arquivo = "londrina/dataframe_mediana_londrina.csv"),
  list(nome = "Caruaru_PE",    label = "Caruaru/PE",    arquivo = "caruaru/dataframe_mediana_caruaru.csv"),
  list(nome = "Sobral_CE",     label = "Sobral/CE",     arquivo = "sobral/dataframe_mediana_sobral.csv"),
  list(nome = "Imperatriz_MA", label = "Imperatriz/MA", arquivo = "imperatriz/dataframe_mediana_imperatriz.csv")
)

linhas <- list()

for (cidade in cidades) {
  cat("\n---", cidade$label, "---\n")
  dados <- read.csv(cidade$arquivo)

  W <- weightit(f_trat, data = dados, method = "ebal", estimand = "ATE")
  dados$.w <- W$weights
  modelo <- lm(f_out, data = dados, weights = .w)

  s <- sensemakr(modelo, treatment = "tratamento",
                 benchmark_covariates = "nivel_educacional_pais", kd = 1)
  ss <- s$sensitivity_stats
  bd <- s$bounds

  cat(sprintf("  Estimativa WLS(ebal): %.2f | RV(q=1): %.1f%% | RV(alpha=.05): %.1f%%\n",
              ss$estimate, 100 * ss$rv_q, 100 * ss$rv_qa))
  cat(sprintf("  Ajustado @ 1x educ_pais: %.1f [%.1f, %.1f]\n",
              bd$adjusted_estimate[1], bd$adjusted_lower_CI[1], bd$adjusted_upper_CI[1]))

  linhas[[cidade$nome]] <- data.frame(
    cidade = cidade$label,
    est_wls_ebal = ss$estimate,
    rv_q1 = 100 * ss$rv_q, rv_qa = 100 * ss$rv_qa,
    adj_1x = bd$adjusted_estimate[1],
    adj_1x_lo = bd$adjusted_lower_CI[1], adj_1x_hi = bd$adjusted_upper_CI[1]
  )
}

saida <- do.call(rbind, linhas)
write.csv(saida, file.path(OUTPUT_DIR, "sensemakr_weighted.csv"), row.names = FALSE)

cat("\n", strrep("=", 78), "\n SENSEMAKR SOBRE WLS-EBAL (comparar com Tabela 5 do paper, OLS)\n",
    strrep("=", 78), "\n")
print(saida, row.names = FALSE)
