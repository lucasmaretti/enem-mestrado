# =============================================================================
# Bootstrap de 2 estágios para a SE do AIPW (resposta a referee de estatística).
#
# A SE HC3 do estimador principal (avg_comparisons) trata os pesos IPW como
# FIXOS — não propaga a incerteza de ter estimado e(X) no 1º estágio. Aqui
# re-estimamos AMBOS os estágios (weightit + modelo de desfecho ponderado) em
# cada réplica bootstrap, dando uma SE que incorpora essa incerteza. Comparamos
# com a HC3 para mostrar que as conclusões não mudam (tabela suplementar).
# =============================================================================

library(WeightIt)
library(marginaleffects)

set.seed(123)
B <- 1000

cidades <- list(
  c("Jundiaí/SP",    "jundiai/dataframe_mediana_jundiai.csv"),
  c("Londrina/PR",   "londrina/dataframe_mediana_londrina.csv"),
  c("Caruaru/PE",    "caruaru/dataframe_mediana_caruaru.csv"),
  c("Sobral/CE",     "sobral/dataframe_mediana_sobral.csv"),
  c("Imperatriz/MA", "imperatriz/dataframe_mediana_imperatriz.csv")
)

cov <- c("faixa_etaria","sexo_M","cor_raca_amarela","cor_raca_indigena",
         "cor_raca_nao_informado","cor_raca_parda","cor_raca_preta",
         "nivel_educacional_pais")
cs     <- paste(cov, collapse = " + ")
f_trat <- as.formula(paste("tratamento ~", cs))
f_out  <- as.formula(paste("media_provas ~ tratamento * (", cs, ")"))

# Estimativa AIPW (g-computation ponderada) num data frame — re-estima os 2 estágios.
aipw_point <- function(d) {
  W <- weightit(f_trat, data = d, method = "glm", estimand = "ATE")
  d$.w <- W$weights
  fit <- lm(f_out, data = d, weights = .w)
  d1 <- d; d1$tratamento <- 1
  d0 <- d; d0$tratamento <- 0
  mu1 <- predict(fit, newdata = d1)
  mu0 <- predict(fit, newdata = d0)
  sum(d$.w * (mu1 - mu0)) / sum(d$.w)
}

# SE HC3 do método principal (para comparação), via avg_comparisons.
aipw_hc3 <- function(d) {
  W <- weightit(f_trat, data = d, method = "glm", estimand = "ATE")
  d$.w <- W$weights
  fit <- lm(f_out, data = d, weights = .w)
  cmp <- avg_comparisons(fit, variables = "tratamento",
                         vcov = "HC3", wts = ".w", newdata = d)
  c(est = cmp$estimate, se = cmp$std.error, lo = cmp$conf.low, hi = cmp$conf.high)
}

cat(sprintf("%-14s | %7s | %8s | %8s | %-18s | %-18s\n",
            "Cidade", "est", "SE_HC3", "SE_boot", "IC95 HC3", "IC95 boot(2-estágios)"))
cat(strrep("-", 95), "\n")

for (c in cidades) {
  d  <- read.csv(c[[2]])
  n  <- nrow(d)
  h  <- aipw_hc3(d)
  bs <- numeric(B)
  for (b in seq_len(B)) {
    idx <- sample.int(n, n, replace = TRUE)
    bs[b] <- aipw_point(d[idx, , drop = FALSE])
  }
  se_b <- sd(bs)
  ci_b <- quantile(bs, c(0.025, 0.975))
  cat(sprintf("%-14s | %7.2f | %8.2f | %8.2f | [%6.2f, %6.2f] | [%6.2f, %6.2f]\n",
              c[[1]], h["est"], h["se"], se_b, h["lo"], h["hi"], ci_b[1], ci_b[2]))
}
