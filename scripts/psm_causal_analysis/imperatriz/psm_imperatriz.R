# Carregar os pacotes
library(Matching)
library(cobalt)
library(ggplot2)

# Ler os dados
dados_enem <- read.csv("imperatriz/dataframe_mediana_imperatriz.csv")

# Definir variáveis
covariaveis <- c("faixa_etaria", "cor_raca_branca", "cor_raca_parda", "cor_raca_preta",
                 "cor_raca_indigena", "nivel_educacional_pais_0.5", "nivel_educacional_pais_1.0",
                 "nivel_educacional_pais_1.5", "nivel_educacional_pais_2.0",
                 "nivel_educacional_pais_2.5", "nivel_educacional_pais_3.0", 
                 "nivel_educacional_pais_3.5", "nivel_educacional_pais_4.0",
                 "nivel_educacional_pais_4.5")

X <- dados_enem[, covariaveis]
tratamento <- dados_enem$tratamento
desfecho <- dados_enem$media_provas

# Estimar o propensity score
ps_model <- glm(tratamento ~ ., data = X, family = binomial)
pscore <- ps_model$fitted.values

# Visualizar distribuição dos propensity scores
ggplot(df_pscore, aes(x = pscore, fill = tratamento)) +
  geom_density(alpha = 0.5) +
  geom_vline(xintercept = c(0.25, 0.75), linetype = "dashed", color = "black") +
  labs(title = "Distribuição do Propensity Score com Região de Suporte Comum",
       subtitle = "Linhas tracejadas indicam limites aproximados do suporte comum",
       x = "Propensity Score", fill = "Tratamento") +
  theme_minimal()

# Verificar common support
summary(dados_enem$pscore[dados_enem$tratamento == 0])
summary(dados_enem$pscore[dados_enem$tratamento == 1])

# Executar o pareamento com Bias Adjustment e erros padrão de Abadie & Imbens
set.seed(123)

pareamento <- Match(Y = desfecho,
                    Tr = tratamento,
                    X = pscore,
                    M = 1,
                    BiasAdjust = TRUE,
                    estimand = "ATE")

# Sumário com erro padrão robusto
summary(pareamento)

print("Intervalo de Confiança A&I:")
print(pareamento$est - 1.96*pareamento$se)
print(pareamento$est + 1.96*pareamento$se)

# Opcional: verificar balanço das covariáveis
love.plot(bal.tab(pareamento, treat = tratamento, covs = X),
          threshold = .1, var.order = "unadjusted")
