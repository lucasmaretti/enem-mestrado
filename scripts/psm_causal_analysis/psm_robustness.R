# =============================================================================
# PSM: Análise de Robustez
#
# Dois objetivos:
#   1. Rosenbaum Bounds: quão forte precisaria ser um confundidor não observado
#      para anular os resultados causais?
#   2. Sensibilidade ao Mediador: o nível educacional dos pais está agindo como
#      confundidor puro ou absorvendo parte do efeito causal da renda?
#
# Contexto: ambas as análises endereçam limitações metodológicas da dissertação
# e são necessárias para eventual publicação em periódico.
# =============================================================================

library(Matching)
library(rbounds)
library(cobalt)
library(ggplot2)

set.seed(123)

# Diretório de saída para plots e tabelas
OUTPUT_DIR <- "robustness_outputs"

# =============================================================================
# CONFIGURAÇÃO DAS CIDADES
# =============================================================================

cidades <- list(
  list(
    nome      = "Jundiai_SP",
    label     = "Jundiaí/SP",
    arquivo   = "jundiai/dataframe_mediana_jundiai.csv",
    estimand  = "ATT"
  ),
  list(
    nome      = "Londrina_PR",
    label     = "Londrina/PR",
    arquivo   = "londrina/dataframe_mediana_londrina.csv",
    estimand  = "ATE"
  ),
  list(
    nome      = "Caruaru_PE",
    label     = "Caruaru/PE",
    arquivo   = "caruaru/dataframe_mediana_caruaru.csv",
    estimand  = "ATE"
  ),
  list(
    nome      = "Sobral_CE",
    label     = "Sobral/CE",
    arquivo   = "sobral/dataframe_mediana_sobral.csv",
    estimand  = "ATE"
  ),
  list(
    nome      = "Imperatriz_MA",
    label     = "Imperatriz/MA",
    arquivo   = "imperatriz/dataframe_mediana_imperatriz.csv",
    estimand  = "ATE"
  )
)

# =============================================================================
# DEFINIÇÃO DAS COVARIÁVEIS
#
# Correções metodológicas aplicadas em relação à dissertação original:
#   1. nivel_educacional_pais tratado como variável contínua (escala 0–5),
#      não como categórica via OHE. Isso preserva a informação ordinal e
#      reduz a dimensionalidade de 10 dummies para 1 variável.
#   2. Categoria de referência para cor_raca = 'branca' (convenção padrão
#      da literatura de inequidade educacional no Brasil). Anteriormente
#      'amarela' era a referência implícita por ordenação alfabética.
#   3. Covariáveis numéricas exportadas sem StandardScaler, para que
#      os diagnósticos de balanço (ASMD) fiquem na escala original.
# =============================================================================

# Modelo A (base): demográficas + educação dos pais — especificação completa
covariaveis_modelo_a <- c(
  "faixa_etaria",
  "sexo_M",
  "cor_raca_amarela", "cor_raca_indigena", "cor_raca_nao_informado",
  "cor_raca_parda", "cor_raca_preta",
  "nivel_educacional_pais"   
)

# Modelo B (sem educ. pais): apenas demográficas
# Propósito: avaliar se nivel_educacional_pais atua como mediador.
# Se ATT_B >> ATT_A, significa que controlar educ. dos pais bloqueia parte
# do efeito causal da renda (papel de mediador parcial).
# Se ATT_B ≈ ATT_A, educ. dos pais age como confundidor puro.
covariaveis_modelo_b <- c(
  "faixa_etaria",
  "sexo_M",
  "cor_raca_amarela", "cor_raca_indigena", "cor_raca_nao_informado",
  "cor_raca_parda", "cor_raca_preta"
)

# =============================================================================
# FUNÇÕES AUXILIARES
# =============================================================================

executar_psm <- function(dados, covariaveis, estimand) {
  X         <- dados[, covariaveis]
  tratamento <- dados$tratamento
  desfecho  <- dados$media_provas

  ps_model <- glm(tratamento ~ ., data = X, family = binomial)
  pscore   <- ps_model$fitted.values

  pareamento <- Match(
    Y          = desfecho,
    Tr         = tratamento,
    X          = pscore,
    M          = 1,
    BiasAdjust = TRUE,
    estimand   = estimand
  )

  return(list(
    pareamento = pareamento,
    desfecho   = desfecho,
    tratamento = tratamento,
    pscore     = pscore,
    X          = X
  ))
}


# Extrai ATT/ATE, SE e IC 95% de um objeto Match
extrair_estimativa <- function(m) {
  list(
    est  = as.numeric(m$pareamento$est),
    se   = as.numeric(m$pareamento$se),
    ic_lo = as.numeric(m$pareamento$est) - 1.96 * as.numeric(m$pareamento$se),
    ic_hi = as.numeric(m$pareamento$est) + 1.96 * as.numeric(m$pareamento$se)
  )
}


# Rosenbaum Bounds via Wilcoxon signed-rank (psens)
#
# Para cada valor de Gamma, psens() retorna o p-valor máximo ("Upper bound")
# considerando que um confundidor oculto poderia tornar o tratamento Gamma
# vezes mais provável.
#
# Interpretação:
#   Gamma = 1.0 → sem viés oculto (p = p-valor padrão)
#   Gamma = 2.0 → um confundidor poderia dobrar as odds de tratamento
#   Gamma_crítico → valor a partir do qual o Upper bound cruza 0.05
#
# Resultado robusto: Gamma_crítico alto (ex: > 2) significa que precisaria
# de um confundidor muito forte para anular a conclusão.
calcular_rosenbaum <- function(m, gamma_max = 5.0, gamma_inc = 0.25) {
  idx_trat <- m$pareamento$index.treated
  idx_ctrl <- m$pareamento$index.control

  # psens() requer dois vetores separados: respostas dos tratados e dos controles
  y_trat <- m$desfecho[idx_trat]
  y_ctrl <- m$desfecho[idx_ctrl]

  resultado <- psens(y_trat, y_ctrl, Gamma = gamma_max, GammaInc = gamma_inc)
  return(resultado)
}


# Encontra o Gamma crítico (último onde Upper bound < 0.05)
gamma_critico <- function(rb) {
  bounds    <- as.data.frame(rb$bounds)
  col_upper <- names(bounds)[3]  # "Upper bound"
  significativos <- bounds[bounds[[col_upper]] < 0.05, ]
  if (nrow(significativos) == 0) return(NA)
  return(max(significativos$Gamma))
}


# Gera e salva plot dos Rosenbaum Bounds
plot_rosenbaum <- function(rb, cidade_label, arquivo_saida) {
  bounds_df       <- as.data.frame(rb$bounds)
  names(bounds_df) <- c("Gamma", "Lower", "Upper")

  p <- ggplot(bounds_df, aes(x = Gamma)) +
    geom_line(aes(y = Upper, color = "Upper bound (conservador)"), linewidth = 1) +
    geom_line(aes(y = Lower, color = "Lower bound"), linewidth = 1, linetype = "dashed") +
    geom_hline(yintercept = 0.05, linetype = "dotted", color = "red", linewidth = 0.8) +
    annotate("text", x = max(bounds_df$Gamma) * 0.85, y = 0.07,
             label = "p = 0.05", color = "red", size = 3.5) +
    scale_color_manual(values = c("Upper bound (conservador)" = "#2c7bb6",
                                  "Lower bound"               = "#abd9e9")) +
    labs(
      title    = paste("Análise de Sensibilidade de Rosenbaum —", cidade_label),
      subtitle = "Teste de Wilcoxon signed-rank. Região significativa: Upper bound < 0.05",
      x        = expression(Gamma ~ "(razão de odds do viés oculto)"),
      y        = "p-valor",
      color    = NULL
    ) +
    theme_minimal(base_size = 12) +
    theme(legend.position = "bottom")

  ggsave(arquivo_saida, p, width = 8, height = 5, dpi = 150)
  cat("  Plot salvo:", arquivo_saida, "\n")
}


# Gera e salva plot comparativo da análise de mediador
plot_mediador <- function(resultados_cidades) {
  df <- do.call(rbind, lapply(resultados_cidades, function(r) {
    data.frame(
      cidade  = r$label,
      modelo  = c("Modelo A\n(com educ. pais)", "Modelo B\n(sem educ. pais)"),
      est     = c(r$a$est, r$b$est),
      ic_lo   = c(r$a$ic_lo, r$b$ic_lo),
      ic_hi   = c(r$a$ic_hi, r$b$ic_hi)
    )
  }))

  p <- ggplot(df, aes(x = modelo, y = est, color = modelo)) +
    geom_point(size = 3) +
    geom_errorbar(aes(ymin = ic_lo, ymax = ic_hi), width = 0.2, linewidth = 0.8) +
    facet_wrap(~cidade) +
    geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
    scale_color_manual(values = c("#d7191c", "#2c7bb6")) +
    labs(
      title    = "Análise de Mediador: Efeito de Controlar Educação dos Pais",
      subtitle = "Modelo A (completo) vs. Modelo B (sem nível educacional dos pais)\nIC 95% Abadie-Imbens",
      x        = NULL,
      y        = "Efeito Estimado (pontos no ENEM)",
      color    = NULL
    ) +
    theme_minimal(base_size = 12) +
    theme(legend.position = "none")

  arquivo <- file.path(OUTPUT_DIR, "mediador_comparacao.png")
  ggsave(arquivo, p, width = 10, height = 5, dpi = 150)
  cat("  Plot mediador salvo:", arquivo, "\n")
}

# =============================================================================
# EXECUÇÃO PRINCIPAL
# =============================================================================

resultados_cidades <- list()

for (cidade in cidades) {

  cat("\n", strrep("=", 65), "\n")
  cat(" CIDADE:", cidade$label, "| Estimand:", cidade$estimand, "\n")
  cat(strrep("=", 65), "\n")

  dados <- read.csv(cidade$arquivo)

  # --- Modelo A: covariáveis completas ---
  cat("\n[Modelo A] Todas as covariáveis (base)\n")
  mA    <- executar_psm(dados, covariaveis_modelo_a, cidade$estimand)
  estA  <- extrair_estimativa(mA)
  cat(sprintf("  Estimativa: %.2f | SE: %.2f | IC 95%%: [%.2f, %.2f]\n",
              estA$est, estA$se, estA$ic_lo, estA$ic_hi))

  # --- Modelo B: sem educação dos pais ---
  cat("\n[Modelo B] Sem nível educacional dos pais\n")
  mB    <- executar_psm(dados, covariaveis_modelo_b, cidade$estimand)
  estB  <- extrair_estimativa(mB)
  cat(sprintf("  Estimativa: %.2f | SE: %.2f | IC 95%%: [%.2f, %.2f]\n",
              estB$est, estB$se, estB$ic_lo, estB$ic_hi))

  diff_abs  <- estB$est - estA$est
  diff_pct  <- diff_abs / estA$est * 100
  cat(sprintf("\n  Diferença B - A: %+.2f pontos (%+.1f%%)\n", diff_abs, diff_pct))
  if (diff_pct > 10) {
    cat("  >> Sinal de mediação: remover educ. dos pais aumenta substancialmente o ATT.\n")
    cat("     Interpretação: nivel_educacional_pais absorve parte do efeito causal da renda.\n")
  } else {
    cat("  >> Sinal fraco de mediação: nivel_educacional_pais age principalmente como confundidor.\n")
  }

  # --- Rosenbaum Bounds ---
  cat("\n[Rosenbaum Bounds] Sensibilidade ao confundimento não observado\n")
  rb <- calcular_rosenbaum(mA, gamma_max = 5.0, gamma_inc = 0.25)
  gc <- gamma_critico(rb)
  cat(sprintf("  Gamma crítico (último Gamma com p < 0.05): %.2f\n", gc))
  cat("  Interpretação: para anular o resultado, um confundidor oculto precisaria\n")
  cat(sprintf("  tornar o tratamento %.2fx mais provável nos tratados.\n", gc))
  cat("\n  Tabela completa:\n")
  print(rb)

  # Salvar plot Rosenbaum
  arquivo_rb <- file.path(OUTPUT_DIR,
                          paste0("rosenbaum_", cidade$nome, ".png"))
  plot_rosenbaum(rb, cidade$label, arquivo_rb)

  # Armazenar para tabela resumo e plot mediador
  resultados_cidades[[cidade$nome]] <- list(
    label    = cidade$label,
    estimand = cidade$estimand,
    a        = estA,
    b        = estB,
    rb       = rb,
    gc       = gc
  )
}

# =============================================================================
# TABELA RESUMO — ANÁLISE DE MEDIADOR
# =============================================================================

cat("\n\n", strrep("=", 75), "\n")
cat(" TABELA 1: ANÁLISE DE MEDIADOR\n")
cat(strrep("=", 75), "\n")
cat(sprintf(" %-14s | %-8s | %-14s | %-14s | %-8s | %-6s\n",
            "Cidade", "Estimand",
            "ATT Modelo A", "ATT Modelo B",
            "Δ (pts)", "Δ (%)"))
cat(" ", strrep("-", 73), "\n")

for (nome in names(resultados_cidades)) {
  r        <- resultados_cidades[[nome]]
  diff_abs <- r$b$est - r$a$est
  diff_pct <- diff_abs / r$a$est * 100
  cat(sprintf(" %-14s | %-8s | %6.2f [%5.2f,%5.2f] | %6.2f [%5.2f,%5.2f] | %+7.2f | %+5.1f%%\n",
              r$label, r$estimand,
              r$a$est, r$a$ic_lo, r$a$ic_hi,
              r$b$est, r$b$ic_lo, r$b$ic_hi,
              diff_abs, diff_pct))
}

# =============================================================================
# TABELA RESUMO — ROSENBAUM BOUNDS
# =============================================================================

cat("\n\n", strrep("=", 65), "\n")
cat(" TABELA 2: ROSENBAUM BOUNDS (Modelo A)\n")
cat(strrep("=", 65), "\n")
cat(sprintf(" %-14s | %-12s | %-35s\n",
            "Cidade", "Γ crítico", "Interpretação"))
cat(" ", strrep("-", 63), "\n")

for (nome in names(resultados_cidades)) {
  r  <- resultados_cidades[[nome]]
  gc <- r$gc
  interpretacao <- if (gc >= 3.0) {
    "Muito robusto (confundidor forte necessário)"
  } else if (gc >= 2.0) {
    "Robusto (confundidor moderado necessário)"
  } else if (gc >= 1.5) {
    "Moderadamente robusto"
  } else {
    "Fraco — resultado sensível a viés oculto"
  }
  cat(sprintf(" %-14s | %-12.2f | %-35s\n", r$label, gc, interpretacao))
}

# Gerar plot comparativo do mediador
cat("\n")
plot_mediador(resultados_cidades)

cat("\n", strrep("=", 65), "\n")
cat(" Análise concluída. Outputs salvos em:", OUTPUT_DIR, "\n")
cat(strrep("=", 65), "\n")
