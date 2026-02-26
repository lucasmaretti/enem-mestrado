# ===============================================================================
# PROPENSITY SCORE MATCHING - DADOS ENEM
# Implementação com Erros Robustos de Abadie e Imbens
# ===============================================================================

# Carregar pacotes necessários
library(MatchIt)      # Para propensity score matching
library(optmatch)     # Algoritmos de matching adicionais
library(cobalt)       # Para checagem de balance
library(WeightIt)     # Pesos para matching
library(marginaleffects) # Para efeitos marginais
library(sandwich)     # Erros robustos
library(lmtest)       # Testes robustos
library(Matching)     # Pacote Matching com implementação AI
library(dplyr)
library(ggplot2)

# ===============================================================================
# 1. PREPARAÇÃO DOS DADOS
# ===============================================================================

# Exemplo de estrutura dos dados do ENEM (adapte conforme seus dados)
# Assumindo que você tem:
# - treatment: variável binária de tratamento (ex: escola pública vs privada)
# - outcome: variável de resultado (ex: nota no ENEM)
# - covariates: variáveis de controle

# Carregar seus dados
dados_enem <- read.csv("jundiai/dataframe_mediana_jundiai.csv")

# ===============================================================================
# 2. ANÁLISE EXPLORATÓRIA E BALANCE INICIAL
# ===============================================================================

# Verificar balance inicial das covariáveis
formula_pscore <- tratamento ~ faixa_etaria + cor_raca_branca + 
  cor_raca_parda + cor_raca_preta + cor_raca_indigena + nivel_educacional_pais_0.5 +
  nivel_educacional_pais_1.0 + nivel_educacional_pais_1.5 + nivel_educacional_pais_2.0 +
  nivel_educacional_pais_2.5 + nivel_educacional_pais_3.0

# Balance antes do matching
bal_pre <- bal.tab(formula_pscore, data = dados_enem, 
                   estimand = "ATT", thresholds = c(m = 0.1))
print(bal_pre)

# Visualizar diferenças antes do matching
love.plot(formula_pscore, data = dados_enem, 
          stat = "mean.diffs", threshold = 0.1,
          title = "Balance das Covariáveis - Antes do Matching")

# ===============================================================================
# 3. ESTIMAÇÃO DO PROPENSITY SCORE
# ===============================================================================

# Modelo logístico para propensity score
modelo_pscore <- glm(formula_pscore, family = binomial, data = dados_enem)
summary(modelo_pscore)

# Adicionar propensity scores aos dados
dados_enem$pscore <- predict(modelo_pscore, type = "response")

# Visualizar distribuição dos propensity scores
ggplot(dados_enem, aes(x = pscore, fill = factor(tratamento))) +
  geom_histogram(alpha = 0.7, position = "identity", bins = 30) +
  labs(title = "Distribuição dos Propensity Scores",
       x = "Propensity Score", y = "Frequência",
       fill = "Renda") +
  theme_minimal()

# Verificar common support
summary(dados_enem$pscore[dados_enem$tratamento == 0])
summary(dados_enem$pscore[dados_enem$tratamento == 1])

# ===============================================================================
# 4. MATCHING COM DIFERENTES ALGORITMOS
# ===============================================================================

# 4.1 Nearest Neighbor Matching (1:1 sem reposição)
match_nn <- matchit(formula_pscore, data = dados_enem,
                    method = "nearest", distance = "glm",
                    ratio = 1, replace = FALSE, caliper = 0.1)

summary(match_nn)

# 4.2 Matching com caliper (recomendado: 0.2 * sd do logit do propensity score)
caliper_val <- 0.2 * sd(qlogis(dados_enem$pscore))

match_caliper <- matchit(formula_pscore, data = dados_enem,
                         method = "nearest", distance = "glm",
                         ratio = 1, replace = FALSE, 
                         caliper = caliper_val)

summary(match_caliper)

# 4.3 Optimal Matching (requer pacote optmatch)
match_optimal <- matchit(formula_pscore, data = dados_enem,
                         method = "optimal", distance = "glm",
                         ratio = 1)

summary(match_optimal)

# Escolher o melhor modelo baseado no balance
bal_nn <- bal.tab(match_nn, thresholds = c(m = 0.1))
bal_caliper <- bal.tab(match_caliper, thresholds = c(m = 0.1))
bal_optimal <- bal.tab(match_optimal, thresholds = c(m = 0.1))

print("Balance - Nearest Neighbor:")
print(bal_nn)
print("Balance - Com Caliper:")
print(bal_caliper)
print("Balance - Optimal:")
print(bal_optimal)

# ===============================================================================
# 5. VERIFICAÇÃO DE BALANCE PÓS-MATCHING
# ===============================================================================

# Usar o melhor modelo (exemplo: match_caliper)
modelo_final <- match_nn

# Dados matched
dados_matched <- match.data(modelo_final)

# Balance pós-matching
bal_pos <- bal.tab(modelo_final, thresholds = c(m = 0.1))
print(bal_pos)

# Love plot comparando antes e depois
love.plot(modelo_final, stat = "mean.diffs", threshold = 0.1,
          title = "Balance das Covariáveis - Antes vs Depois do Matching")

# ===============================================================================
# 6. ESTIMAÇÃO DO EFEITO DE TRATAMENTO COM ERROS ROBUSTOS ABADIE-IMBENS
# ===============================================================================

# Método 1: Usando o pacote Matching (implementação direta AI)
# Preparar dados para o pacote Matching
Y <- dados_enem$media_provas
Tr <- dados_enem$tratamento
X <- dados_enem[, c("faixa_etaria", "cor_raca_branca", "cor_raca_parda", "cor_raca_preta", "cor_raca_indigena", "nivel_educacional_pais_0.5", "nivel_educacional_pais_1.0", "nivel_educacional_pais_1.5", "nivel_educacional_pais_2.0", "nivel_educacional_pais_2.5", "nivel_educacional_pais_3.0")]

# Matching com erros robustos AI
match_ai <- Match(Y = Y, Tr = Tr, X = X, 
                  M = 1,           # 1:1 matching
                  replace = FALSE, # sem reposição
                  ties = FALSE,    # sem empates
                  CommonSupport = TRUE) # common support

summary(match_ai)

# Método 2: Estimação manual com dados matched + erros robustos
# Modelo linear nos dados matched
modelo_outcome <- lm(media_provas ~ tratamento + faixa_etaria + cor_raca_branca + 
                       cor_raca_parda + cor_raca_preta + cor_raca_indigena + nivel_educacional_pais_0.5 +
                       nivel_educacional_pais_1.0 + nivel_educacional_pais_1.5 + nivel_educacional_pais_2.0 +
                       nivel_educacional_pais_2.5 + nivel_educacional_pais_3.0,
                     data = dados_matched, 
                     weights = weights)

# Erros robustos clusterizados por pair
# Criar identificador de par
dados_matched$pair_id <- dados_matched$subclass

# Erros robustos clusterizados
erro_robusto <- coeftest(modelo_outcome, 
                         vcov = vcovCL, 
                         cluster = dados_matched$pair_id)

print("Resultados com Erros Robustos Clusterizados:")
print(erro_robusto)

# ===============================================================================
# 7. ANÁLISES DE SENSIBILIDADE
# ===============================================================================

# 7.1 Sensibilidade a variáveis omitidas (usando diferentes especificações)
modelos_sensibilidade <- list(
  "Modelo Base" = lm(media_provas ~ tratamento, 
                     data = dados_matched, weights = weights),
  
  "Com Controles Demográficos" = lm(media_provas ~ tratamento + faixa_etaria + cor_raca_branca, 
                                    data = dados_matched, weights = weights),
  
  "Modelo Completo" = lm(media_provas ~ tratamento + faixa_etaria + cor_raca_branca + 
                           cor_raca_parda + cor_raca_preta + cor_raca_indigena + nivel_educacional_pais_0.5 +
                           nivel_educacional_pais_1.0 + nivel_educacional_pais_1.5 + nivel_educacional_pais_2.0 +
                           nivel_educacional_pais_2.5 + nivel_educacional_pais_3.0,
                         data = dados_matched, weights = weights)
)

# Comparar coeficientes
coefs_sensibilidade <- sapply(modelos_sensibilidade, function(m) coef(m)["tratamento"])
print("Análise de Sensibilidade - Coeficientes do Tratamento:")
print(coefs_sensibilidade)

# 7.2 Bootstrapping para intervalos de confiança robustos
boot_ate <- function(data, indices) {
  boot_data <- data[indices, ]
  
  # Re-fazer matching na amostra bootstrap
  match_boot <- matchit(formula_pscore, data = boot_data,
                        method = "nearest", distance = "glm",
                        ratio = 1, replace = FALSE, caliper = caliper_val)
  
  # Dados matched
  data_matched_boot <- match.data(match_boot)
  
  # Estimar ATE
  modelo_boot <- lm(media_provas ~ tratamento +  faixa_etaria + cor_raca_branca +  cor_raca_parda + cor_raca_preta + nivel_educacional_pais_0.5 + nivel_educacional_pais_1.0 + nivel_educacional_pais_1.5, 
                    data = data_matched_boot, 
                    weights = weights)
  
  return(coef(modelo_boot)["tratamento"])
}

# Executar bootstrap (pode demorar)
library(boot)
set.seed(123)
boot_results <- boot(dados_enem, boot_ate, R = 1000) # Aumente R para mais precisão

# Intervalo de confiança bootstrap
boot_ci <- boot.ci(boot_results, type = "perc")
print("Intervalo de Confiança Bootstrap:")
print(boot_ci)

# ===============================================================================
# 8. RELATÓRIO FINAL
# ===============================================================================

cat("\n===============================================================================")
cat("\n                         RELATÓRIO FINAL - PSM")
cat("\n===============================================================================\n")

cat("1. AMOSTRA:\n")
cat(sprintf("   - Total de observações: %d\n", nrow(dados_enem)))
cat(sprintf("   - Tratados Renda acima do limiar): %d\n", sum(dados_enem$tratamento)))
cat(sprintf("   - Controles (Renda abaixo do limiar): %d\n", sum(1 - dados_enem$tratamento)))

cat("\n2. MATCHING:\n")
cat(sprintf("   - Observações matched: %d\n", nrow(dados_matched)))
cat(sprintf("   - Pares formados: %d\n", length(unique(dados_matched$subclass))))

cat("\n3. RESULTADOS PRINCIPAIS:\n")
if(exists("match_ai")) {
  cat(sprintf("   - ATE (Matching package): %.2f\n", match_ai$est))
  cat(sprintf("   - Erro padrão AI: %.2f\n", match_ai$se))
  cat(sprintf("   - IC 95%%: [%.2f, %.2f]\n", 
              match_ai$est - 1.96*match_ai$se.standard, 
              match_ai$est + 1.96*match_ai$se.standard))
}

cat(sprintf("   - ATE (Regressão pós-matching): %.2f\n", 
            erro_robusto["tratamento", "Estimate"]))
cat(sprintf("   - Erro padrão robusto: %.2f\n", 
            erro_robusto["tratamento", "Std. Error"]))

cat("\n4. INTERPRETAÇÃO:\n")
cat("   O efeito estimado representa a diferença média na nota do ENEM\n")
cat("   entre estudantes de rendas acima e abaixo do limiar mediano, controlando para\n")
cat("   as características observáveis através do propensity score matching.\n")

cat("\n===============================================================================\n")

# Salvar resultados
save(dados_matched, modelo_final, match_ai, erro_robusto, boot_results,
     file = "resultados_psm_enem.RData")

cat("Resultados salvos em 'resultados_psm_enem.RData'\n")