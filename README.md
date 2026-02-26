# Da Predição à Causalidade: Influências Socioeconômicas no Desempenho do ENEM 2023

> Dissertação de Mestrado — MECAI (Mestrado Profissional em Matemática, Estatística e Computação Aplicadas à Indústria), ICMC/USP, São Carlos, 2025.
>
> **Autor:** Lucas Maretti
> 
> **Orientador:** Prof. Dr. Paulino Ribeiro Villas Boas

---

## Visão Geral

Este projeto investiga as influências socioeconômicas no desempenho dos estudantes no **ENEM 2023**, integrando modelos preditivos de **machine learning** com metodologia de **inferência causal**.

O trabalho percorre os três degraus da [*Escada da Causalidade*](https://medium.com/causal-inference/the-ladder-of-causation-climbing-up-in-the-world-of-causal-inference-2-15-7539f92c280d/) de Judea Pearl:

1. **Associação** — modelos de ML identificam quais variáveis mais se correlacionam com alto desempenho
2. **Intervenção** — a análise causal pergunta: *se a renda familiar de um estudante aumentasse, sua nota melhoraria?*
3. **Contrafactual** — estimação de efeitos causais individuais via Pareamento por Escore de Propensão (PSM)

O principal achado é que estudantes de famílias com maior renda obtêm, em média, **40 a 50 pontos a mais** no ENEM — uma diferença suficiente para determinar o acesso a cursos competitivos em universidades federais.

---

## Perguntas de Pesquisa

- É possível identificar, com machine learning, estudantes com potencial de obter nota acima de 650 pontos (limiar comum para ingresso em universidades federais)?
- Quais variáveis são os preditores mais relevantes do desempenho no ENEM?
- A renda familiar exerce um efeito **causal** sobre a nota, ou a relação é meramente correlacional?
- Qual a magnitude desse efeito causal e ele é consistente entre diferentes regiões do Brasil?

---

## Metodologia

### Pipeline de Dados

O processamento dos microdados do ENEM 2023 foi projetado para lidar com um volume de ~3,9 milhões de registros e ~1,7 GB em CSV. O pipeline envolveu:

- **Conversão de encoding:** o arquivo bruto do INEP está em ISO-8859-1 e foi convertido para UTF-8 via script Python para compatibilidade com as ferramentas de processamento.
- **Filtragem e transformação com DuckDB + SQL:** utilizou-se o [DuckDB](https://duckdb.org/) — um banco de dados analítico in-process — para executar queries SQL diretamente sobre o CSV em memória, sem necessidade de um servidor de banco de dados. Isso permitiu filtrar, agregar e criar variáveis derivadas de forma eficiente.
- **Armazenamento em Parquet:** os dados processados foram exportados no formato [Apache Parquet](https://parquet.apache.org/), reduzindo o volume de ~1,7 GB para ~144 MB com compressão colunar, acelerando significativamente as etapas seguintes de modelagem.

### Modelagem Preditiva

Problema de classificação binária: estudantes com média **acima de 650 pontos** (13% da amostra) vs. abaixo.

As features foram construídas a partir do questionário socioeconômico do ENEM, com engenharia de variáveis incluindo renda per capita, índice educacional dos pais e indicadores de acesso tecnológico. Os modelos foram avaliados pela métrica **AUPRC** (Área sob a Curva Precisão-Recall), mais adequada para conjuntos desbalanceados.

| Modelo | AUPRC |
|---|---|
| Regressão Logística (baseline) | — |
| Random Forest | 0,411 |
| LightGBM | 0,428 |
| **XGBoost** | **0,496** ✓ |

Principais preditores identificados: **renda per capita** e **nível educacional dos pais**.

### Inferência Causal — Propensity Score Matching (PSM)

Para reduzir a heterogeneidade não observada presente nos dados nacionais, a análise causal foi restrita a três municípios de regiões distintas do país:

- **Jundiaí/SP** (Sudeste)
- **Caruaru/PE** (Nordeste)
- **Imperatriz/MA** (Norte/Nordeste)

Os datasets por município foram preparados em Python e a análise de PSM foi inteiramente implementada em **R**, utilizando os pacotes [`Matching`](https://cran.r-project.org/package=Matching) e [`MatchIt`](https://cran.r-project.org/package=MatchIt). O algoritmo de pareamento por vizinho mais próximo foi aplicado, com intervalos de confiança estimados pelo erro padrão de Abadie-Imbens. As estimativas foram verificadas com diferentes limiares de renda (percentis 25, 50 e 75) como análise de sensibilidade.

**Tratamento:** renda familiar per capita acima da mediana local. **Covariáveis:** sexo, raça/cor, faixa etária, nível educacional dos pais.

| Cidade | ATT | IC 95% |
|---|---|---|
| Jundiaí/SP | 43,8 pts | [36,3; 51,3] |
| Caruaru/PE | 44,6 pts | [37,7; 51,5] |
| Imperatriz/MA | 44,7 pts | [38,5; 50,9] |

Redução do viés nas covariáveis após o matching: **>90%** em todas as variáveis. Resultados robustos a diferentes limiares de renda.

---

## Estrutura do Repositório

```
.
├── data/
│   ├── raw/                        # Microdados brutos do ENEM 2023 (~1,7 GB)
│   ├── interim/                    # CSV convertido para UTF-8 + dados do Censo IBGE
│   ├── external/                   # Shapefiles dos estados brasileiros
│   └── processed/                  # Parquet filtrado e splits treino/teste
│
├── notebooks/
│   ├── exploration/
│   │   └── eda.ipynb               # Análise exploratória dos dados
│   └── modeling/
│       ├── machine_learning.ipynb  # Treinamento e avaliação dos modelos de ML
│       └── plots/                  # Gráficos de feature importance, DAG, etc.
│
├── scripts/
│   ├── data_preparation/
│   │   └── prepare_causal_data.py  # Prepara os datasets por município para o PSM
│   └── psm_causal_analysis/        # Scripts R para o Propensity Score Matching
│       ├── psm.R                   # Script principal de PSM
│       ├── jundiai/
│       ├── caruaru/
│       └── imperatriz/
│
└── src/
    ├── data/
    │   ├── enem_convert_encoding.py    # Conversão de encoding ISO-8859-1 → UTF-8
    │   ├── enem_data_processing.py     # Filtragem via DuckDB/SQL → exportação Parquet
    │   └── sql/                        # Queries SQL de filtragem
    └── utils/
        ├── data_loader.py              # Carregamento do Parquet e split treino/teste
        ├── preprocessing.py            # ENEMPreprocessor (engenharia de features)
        └── auxiliary_plots.py          # Utilitários de visualização com Plotly
```

---

## Instalação

**Requisitos:** Python 3.12, R

```bash
# Clone o repositório
git clone <repo-url>
cd enem

# Instale as dependências Python
pip install -r requirements.txt
# ou, com Poetry:
poetry install
```

Pacotes R necessários:
```r
install.packages(c("Matching", "MatchIt", "ggplot2", "dplyr"))
```

Configure os caminhos de dados no arquivo `.env`:
```
RAW_DATA_PATH=data/raw/MICRODADOS_ENEM_2023.csv
PARQUET_FILE_PATH=data/processed/enem_2023_filtered.parquet
TRAIN_FILE_PATH=data/processed/train.csv
TEST_FILE_PATH=data/processed/test.csv
```

> **Nota:** Os microdados brutos (~1,7 GB) devem ser baixados separadamente no [site oficial do INEP](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/enem).

---

## Reproduzindo as Análises

### 1. Processamento dos Dados

```bash
# Converter encoding do CSV bruto (ISO-8859-1 → UTF-8)
python src/data/enem_convert_encoding.py

# Filtrar com DuckDB/SQL e exportar para Parquet
python src/data/enem_data_processing.py
```

### 2. Análise Exploratória

Abra e execute `notebooks/exploration/eda.ipynb`.

### 3. Modelagem Preditiva

Abra e execute `notebooks/modeling/machine_learning.ipynb`.

### 4. Análise Causal (PSM em R)

```bash
# Preparar os datasets por município
python scripts/data_preparation/prepare_causal_data.py
```

Em seguida, execute os scripts R para cada cidade:
```r
source("scripts/psm_causal_analysis/jundiai/psm_jundiai.R")
source("scripts/psm_causal_analysis/caruaru/psm_caruaru.R")
source("scripts/psm_causal_analysis/imperatriz/psm_imperatriz.R")
```

---

## Principais Resultados

- A análise exploratória identificou uma diferença de **~166 pontos** na média do ENEM entre os extremos da distribuição socioeconômica.
- O XGBoost obteve **AUPRC = 0,496**, o melhor entre todos os modelos testados, com renda per capita e nível educacional dos pais como os preditores mais influentes.
- O PSM confirmou um **efeito causal de 40 a 50 pontos** atribuível à maior renda familiar, consistente entre as três cidades analisadas.
- O efeito é mais pronunciado nos limiares inferiores de renda, sugerindo que sair da faixa de menor renda gera ganhos educacionais desproporcionalmente maiores.

---

## Stack Tecnológica

| Camada | Ferramentas |
|---|---|
| Processamento de dados | Python, DuckDB, SQL, Apache Parquet |
| Modelagem preditiva | Scikit-Learn, XGBoost, LightGBM, MLflow |
| Inferência causal | R (`Matching`, `MatchIt`) |
| Visualização | Matplotlib, Seaborn, Plotly, GeoPandas |
| Notebooks | Jupyter |

---

## Citação

```
MARETTI, L. C. L. Da predição à causalidade: análise das influências socioeconômicas
no desempenho do ENEM 2023 com métodos estatísticos e de Machine Learning.
Dissertação (Mestrado Profissional – MECAI) – ICMC/USP, São Carlos, 2025.
```

---

## Licença

MIT
