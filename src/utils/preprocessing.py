import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.compose import ColumnTransformer
from sklearn.preprocessing import StandardScaler, OneHotEncoder
import joblib
from typing import Dict, List, Tuple, Optional, Union

class ENEMPreprocessor:
    """
    Classe para automatizar o pré-processamento de dados do ENEM para tarefas de machine learning.
    Realiza feature engineering, criação de target, seleção de variáveis e pré-processamento de dados.
    """
    
    def __init__(
        self, 
        target_threshold: float = 650.0,
        test_size: float = 0.3,
        random_state: int = 42,
        exclude_municipalities: bool = True
    ):
        """
        Inicializa o pré-processador de dados do ENEM.
        
        Args:
            target_threshold: Limiar para classificação binária da média das provas
            test_size: Proporção do conjunto de dados a ser usada como validação
            random_state: Semente para reprodutibilidade
            exclude_municipalities: Se True, exclui a coluna 'municipio_escola'
        """
        self.target_threshold = target_threshold
        self.test_size = test_size
        self.random_state = random_state
        self.exclude_municipalities = exclude_municipalities
        
        # Mapeamentos para transformações
        self.education_mapping = {
            'Nunca estudou': 0, 'Nao sabe': 0, 'Fundamental incompleto': 1,
            'Fundamental completo - EM incompleto': 2, 'Ensino médio completo - Ensino superior incompleto': 3, 
            'Superior completo': 4, 'Pos graduacao': 5
        }
        
        self.renda_mapping = {
            'Ate 1320 reais': 1320,
            'De 1320,01 ate 1980 reais': 1650,
            'De 1908,01 ate 2640 reais': 2274,
            'De 2648,01 ate 3300 reais': 2974,
            'De 3300,01 ate 3960 reais': 3630,
            'De 3960,01 ate 5280 reais': 4620,
            'De 5280,01 ate 6600 reais': 5940,
            'De 6600,01 ate 7920 reais': 7260,
            'De 7920,01 ate 9240 reais': 8580,
            'De 9240,01 ate 10560 reais': 9900,
            'De 10560,01 ate 11880 reais': 11220,
            'De 11880,01 ate 13200 reais': 12540,
            'De 13200,01 ate 15840 reais': 14520,
            'De 15840,01 ate 19800 reais': 17820,
            'De 19800,01 ate 26400 reais': 23100,
            'Acima de 26400 reais': 26400,
            'Nenhuma renda': 0
        }
        
        # Lista padrão de variáveis preditoras
        self.pred_vars = [
            'municipio_escola',
            'sexo',
            'cor_raca',
            'tipo_escola',
            'regiao_escola',
            'densidade_pessoas_por_quarto',
            'proporcao_carros',
            'infraestrutura_tecnologica',
            'total_bens_residenciais',
            'nivel_educacional_pais',
            'renda_per_capita',
            'target'
        ]
        
        # Colunas categóricas e numéricas padrão
        self.categorical_features = ['sexo', 'cor_raca', 'regiao_escola']
        
        # Atributos que serão definidos durante o processamento
        self.preprocessor = None
        self.numerical_features = None
        self.df_processed = None
        self.X_train = None
        self.X_val = None
        self.y_train = None
        self.y_val = None
        self.X_train_processed = None
        self.X_val_processed = None
        
    def create_target(self, df: pd.DataFrame) -> pd.DataFrame:
        """
        Cria a variável alvo baseada na média das provas.
        
        Args:
            df: DataFrame do ENEM
            
        Returns:
            DataFrame com a variável alvo adicionada
        """
        df = df.copy()
        df['target'] = df['media_provas'].apply(lambda x: 1 if x > self.target_threshold else 0)
        return df
    
    def feature_engineering(self, df: pd.DataFrame) -> pd.DataFrame:
        """
        Realiza a engenharia de características nos dados do ENEM.
        
        Args:
            df: DataFrame do ENEM
            
        Returns:
            DataFrame com novas características
        """
        df = df.copy()
        
        # 1. Densidade de pessoas por quarto
        df['qtd_quartos_residencia_adjusted'] = df['qtd_quartos_residencia'].replace(0, 1)
        df['densidade_pessoas_por_quarto'] = df['qtd_pessoas_moram_residencia'] / df['qtd_quartos_residencia_adjusted']
        
        # 2. Proporção de carros por pessoa
        df['proporcao_carros'] = df['qtd_carros_residencia'] / df['qtd_pessoas_moram_residencia']
        
        # 3. Infraestrutura tecnológica
        df['infraestrutura_tecnologica'] = (
            (df['acesso_internet'] == 1) &
            ((df['qtd_computadores_residencia'] > 0) | (df['qtd_celulares_residencia'] > 0))
        ).astype(int)
        
        # 4. Número total de bens domésticos
        df['total_bens_residenciais'] = (
            df['qtd_carros_residencia'] + df['qtd_motos_residencia'] + 
            df['qtd_geladeira_residencia'] + df['qtd_freezer_residencia'] + 
            df['qtd_maq_lavar_roupa_residencia'] + df['qtd_maq_secar_roupa_residencia'] +
            df['qtd_microondas_residencia'] + df['qtd_lavalouca_residencia']
        )
        
        # 5. Índice de investimento educacional dos pais
        df['nivel_pai'] = df['serie_estudou_pai'].map(self.education_mapping)
        df['nivel_mae'] = df['serie_estudou_mae'].map(self.education_mapping)
        df['nivel_educacional_pais'] = (df['nivel_pai'] + df['nivel_mae']) / 2
        
        # 6. Renda per capita
        df['renda_mensal_familia'] = df['faixa_renda_mensal_familia'].map(self.renda_mapping)
        df['renda_per_capita'] = df['renda_mensal_familia'] / df['qtd_pessoas_moram_residencia']
        
        return df
    
    def filter_variables(self, df: pd.DataFrame, custom_pred_vars: Optional[List[str]] = None) -> pd.DataFrame:
        """
        Filtra as variáveis preditoras do DataFrame.
        
        Args:
            df: DataFrame do ENEM processado
            custom_pred_vars: Lista personalizada de variáveis preditoras (opcional)
            
        Returns:
            DataFrame filtrado com apenas as variáveis preditoras
        """
        pred_vars_to_use = custom_pred_vars if custom_pred_vars else self.pred_vars
        df_filtered = df[pred_vars_to_use].copy()
        
        if self.exclude_municipalities and 'municipio_escola' in df_filtered.columns:
            df_filtered = df_filtered.drop(columns=['municipio_escola'])
            
        return df_filtered
    
    def split_and_preprocess(self, df_filtered: pd.DataFrame, 
                           custom_categorical: Optional[List[str]] = None) -> Tuple:
        """
        Divide os dados em treino e validação e realiza o pré-processamento.
        
        Args:
            df_filtered: DataFrame filtrado com features e target
            custom_categorical: Lista personalizada de features categóricas (opcional)
            
        Returns:
            Tupla (X_train_processed, X_val_processed, y_train, y_val)
        """
        # Separar features e target
        X = df_filtered.drop(columns=['target'])
        y = df_filtered['target']
        
        # Identificar colunas categóricas e numéricas
        categorical_features = custom_categorical if custom_categorical else self.categorical_features
        self.numerical_features = X.select_dtypes(include=['float64', 'int64']).columns.difference(categorical_features)
        
        # Dividir dados em treino e validação
        X_train, X_val, y_train, y_val = train_test_split(
            X, y, test_size=self.test_size, random_state=self.random_state, stratify=y
        )
        
        # Criar pipeline de pré-processamento
        self.preprocessor = ColumnTransformer(
            transformers=[
                ('num', StandardScaler(), self.numerical_features),
                ('cat', OneHotEncoder(drop='first'), categorical_features)
            ]
        )
        
        # Pré-processar os dados
        X_train_processed = self.preprocessor.fit_transform(X_train)
        X_val_processed = self.preprocessor.transform(X_val)
        
        # Armazenar os dados para uso posterior
        self.X_train, self.X_val = X_train, X_val
        self.y_train, self.y_val = y_train, y_val
        self.X_train_processed, self.X_val_processed = X_train_processed, X_val_processed
        
        return X_train_processed, X_val_processed, y_train, y_val
    
    def get_feature_names(self) -> List[str]:
        """
        Obtém os nomes das features após one-hot encoding.
        
        Returns:
            Lista com os nomes das features processadas
        """
        if not self.preprocessor:
            raise ValueError("Preprocessor não foi inicializado. Execute split_and_preprocess primeiro.")
            
        # Obter nomes das features numéricas
        numeric_features = list(self.numerical_features)
        
        # Obter nomes das features categóricas após one-hot encoding
        categorical_transformer = self.preprocessor.named_transformers_['cat']
        categorical_features = []
        
        # Verificar se o transformador foi ajustado
        if hasattr(categorical_transformer, 'get_feature_names_out'):
            categorical_features = list(categorical_transformer.get_feature_names_out())
        else:
            # Fallback para versões mais antigas do scikit-learn
            categorical_features = [f"cat_feature_{i}" for i in range(
                self.X_train_processed.shape[1] - len(numeric_features))]
            
        return numeric_features + categorical_features
    
    def save_preprocessor(self, filepath: str = 'preprocessor.joblib') -> None:
        """
        Salva o preprocessador em um arquivo.
        
        Args:
            filepath: Caminho para salvar o arquivo
        """
        if not self.preprocessor:
            raise ValueError("Preprocessor não foi inicializado. Execute split_and_preprocess primeiro.")
            
        joblib.dump(self.preprocessor, filepath)
        print(f"Preprocessor salvo em {filepath}")
        
    def load_preprocessor(self, filepath: str = 'preprocessor.joblib') -> None:
        """
        Carrega um preprocessador de um arquivo.
        
        Args:
            filepath: Caminho do arquivo do preprocessador
        """
        self.preprocessor = joblib.load(filepath)
        print(f"Preprocessor carregado de {filepath}")
    
    def process(self, df: pd.DataFrame, custom_pred_vars: Optional[List[str]] = None,
               custom_categorical: Optional[List[str]] = None, 
               save_preprocessor: bool = True,
               preprocessor_path: str = 'preprocessor.joblib') -> Tuple:
        """
        Executa todo o pipeline de processamento em um único método.
        
        Args:
            df: DataFrame original do ENEM
            custom_pred_vars: Lista personalizada de variáveis preditoras (opcional)
            custom_categorical: Lista personalizada de features categóricas (opcional)
            save_preprocessor: Se True, salva o preprocessador
            preprocessor_path: Caminho para salvar o preprocessador
            
        Returns:
            Tupla (X_train_processed, X_val_processed, y_train, y_val, df_processed)
        """
        # Criar target
        df_with_target = self.create_target(df)
        
        # Realizar feature engineering
        df_processed = self.feature_engineering(df_with_target)
        self.df_processed = df_processed
        
        # Filtrar variáveis
        df_filtered = self.filter_variables(df_processed, custom_pred_vars)
        
        # Dividir e pré-processar
        X_train_processed, X_val_processed, y_train, y_val = self.split_and_preprocess(
            df_filtered, custom_categorical
        )
        
        # Salvar preprocessador se solicitado
        if save_preprocessor:
            self.save_preprocessor(preprocessor_path)
            
        print(f"Processamento concluído. Shapes - X_train: {X_train_processed.shape}, X_val: {X_val_processed.shape}")
        
        return X_train_processed, X_val_processed, y_train, y_val, df_processed
    
    def get_processed_data(self) -> Dict:
        """
        Retorna todos os dados processados em um dicionário.
        
        Returns:
            Dicionário com os dados processados
        """
        if not self.X_train_processed is None:
            return {
                'X_train': self.X_train,
                'X_val': self.X_val,
                'y_train': self.y_train,
                'y_val': self.y_val,
                'X_train_processed': self.X_train_processed,
                'X_val_processed': self.X_val_processed,
                'df_processed': self.df_processed,
                'preprocessor': self.preprocessor
            }
        else:
            raise ValueError("Dados ainda não foram processados. Execute o método process primeiro.")
        
import pandas as pd

def adicionar_variaveis_socioeconomicas(df):
    # 1. Densidade de pessoas por quarto
    df['qtd_quartos_residencia_adjusted'] = df['qtd_quartos_residencia'].replace(0, 1)
    df['densidade_pessoas_por_quarto'] = df['qtd_pessoas_moram_residencia'] / df['qtd_quartos_residencia_adjusted']

    # 2. Proporção de carros por pessoa
    df['proporcao_carros'] = df['qtd_carros_residencia'] / df['qtd_pessoas_moram_residencia']

    # 3. Infraestrutura tecnológica
    df['infraestrutura_tecnologica'] = (
        (df['acesso_internet'] == 1) &
        ((df['qtd_computadores_residencia'] > 0) | (df['qtd_celulares_residencia'] > 0))
    ).astype(int)

    # 4. Número total de bens domésticos
    df['total_bens_residenciais'] = (
        df['qtd_carros_residencia'] + df['qtd_motos_residencia'] + 
        df['qtd_geladeira_residencia'] + df['qtd_freezer_residencia'] + 
        df['qtd_maq_lavar_roupa_residencia'] + df['qtd_maq_secar_roupa_residencia'] +
        df['qtd_microondas_residencia'] + df['qtd_lavalouca_residencia']
    )

    # 5. Índice de investimento educacional dos pais
    education_mapping = {
        'Nunca estudou': 0, 'Nao sabe': 0, 'Fundamental incompleto': 1,
        'Fundamental completo - EM incompleto': 2,
        'Ensino médio completo - Ensino superior incompleto': 3, 
        'Superior completo': 4, 'Pos graduacao': 5
    }
    df['nivel_pai'] = df['serie_estudou_pai'].map(education_mapping)
    df['nivel_mae'] = df['serie_estudou_mae'].map(education_mapping)
    df['nivel_educacional_pais'] = (df['nivel_pai'] + df['nivel_mae']) / 2

    # 6. Renda per capita
    renda_mapping = {
        'Ate 1320 reais': 1320,
        'De 1320,01 ate 1980 reais': 1650,
        'De 1908,01 ate 2640 reais': 2274,
        'De 2648,01 ate 3300 reais': 2974,
        'De 3300,01 ate 3960 reais': 3630,
        'De 3960,01 ate 5280 reais': 4620,
        'De 5280,01 ate 6600 reais': 5940,
        'De 6600,01 ate 7920 reais': 7260,
        'De 7920,01 ate 9240 reais': 8580,
        'De 9240,01 ate 10560 reais': 9900,
        'De 10560,01 ate 11880 reais': 11220,
        'De 11880,01 ate 13200 reais': 12540,
        'De 13200,01 ate 15840 reais': 14520,
        'De 15840,01 ate 19800 reais': 17820,
        'De 19800,01 ate 26400 reais': 23100,
        'Acima de 26400 reais': 26400,
        'Nenhuma renda': 0
    }
    df['renda_mensal_familia'] = df['faixa_renda_mensal_familia'].map(renda_mapping)
    df['renda_per_capita'] = df['renda_mensal_familia'] / df['qtd_pessoas_moram_residencia']

    return df

import matplotlib.pyplot as plt
import seaborn as sns
from scipy import stats

def analisar_distribuicao_notas(df, coluna_notas='media_provas'):
    """
    Gera gráficos e estatísticas descritivas para uma coluna de notas do ENEM.
    
    Parâmetros:
        df (pd.DataFrame): DataFrame com os dados.
        coluna_notas (str): Nome da coluna que contém as notas.
    """

    # Configurando estilo do gráfico
    plt.rcParams['figure.figsize'] = (12, 8)
    plt.rcParams['font.size'] = 12

    # Estatísticas descritivas
    stats_notas = df[coluna_notas].describe()
    print("Estatísticas Descritivas das Notas:")
    print(stats_notas)

    # Medidas adicionais
    media = df[coluna_notas].mean()
    mediana = df[coluna_notas].median()
    desvio_padrao = df[coluna_notas].std()
    skewness = df[coluna_notas].skew()
    kurtosis = df[coluna_notas].kurtosis()
    q1 = df[coluna_notas].quantile(0.25)
    q3 = df[coluna_notas].quantile(0.75)
    iqr = q3 - q1

    # Gráfico: histograma + densidade + boxplot
    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(12, 10), gridspec_kw={'height_ratios': [2, 1]})

    # Histograma com curva de densidade
    sns.histplot(df[coluna_notas], kde=True, color='skyblue', ax=ax1, bins=50)

    ax1.axvline(media, color='red', linestyle='--', linewidth=2, label=f'Média: {media:.2f}')
    ax1.axvline(mediana, color='green', linestyle='-', linewidth=2, label=f'Mediana: {mediana:.2f}')
    ax1.axvline(media - desvio_padrao, color='orange', linestyle=':', linewidth=2, label=f'±1 Desvio Padrão: {desvio_padrao:.2f}')
    ax1.axvline(media + desvio_padrao, color='orange', linestyle=':', linewidth=2)

    # Texto com estatísticas
    stats_text = (
        f"Média: {media:.2f}\nMediana: {mediana:.2f}\nDesvio Padrão: {desvio_padrao:.2f}\n"
        f"Assimetria: {skewness:.2f}\nCurtose: {kurtosis:.2f}\n"
        f"Q1 (25%): {q1:.2f}\nQ3 (75%): {q3:.2f}\nIQR: {iqr:.2f}"
    )

    ax1.text(0.95, 0.95, stats_text, transform=ax1.transAxes, 
             bbox=dict(facecolor='white', alpha=0.8, boxstyle='round,pad=0.5'),
             verticalalignment='top', horizontalalignment='right')

    ax1.set_title('Distribuição das Notas no ENEM 2023', fontsize=16, fontweight='bold')
    ax1.set_xlabel('Média das Provas', fontsize=14)
    ax1.set_ylabel('Frequência', fontsize=14)
    ax1.legend(loc='upper left')
    ax1.grid(True, alpha=0.3)

    # Boxplot
    sns.boxplot(x=df[coluna_notas], ax=ax2, color='skyblue')
    ax2.set_title('Box Plot das Notas', fontsize=16, fontweight='bold')
    ax2.set_xlabel('Média das Provas', fontsize=14)
    ax2.grid(True, alpha=0.3)

    plt.tight_layout()
    plt.show()

    # Teste de normalidade (Shapiro-Wilk)
    sample = df[coluna_notas].dropna().sample(min(5000, len(df)))
    shapiro_test = stats.shapiro(sample)
    print("\nTeste de Normalidade (Shapiro-Wilk):")
    print(f"Estatística: {shapiro_test.statistic:.4f}")
    print(f"p-value: {shapiro_test.pvalue:.6f}")
    if shapiro_test.pvalue < 0.05:
        print("A distribuição não segue uma distribuição normal (p < 0.05)")
    else:
        print("A distribuição se aproxima de uma normal (p >= 0.05)")

    # Q-Q plot
    plt.figure(figsize=(10, 6))
    stats.probplot(sample, plot=plt)
    plt.title('Q-Q Plot para Verificação de Normalidade', fontsize=16, fontweight='bold')
    plt.grid(True, alpha=0.3)
    plt.show()

import pandas as pd
from sklearn.preprocessing import OneHotEncoder

def preparar_dados_para_avaliacao_causal(
    df,
    coluna_renda='renda_per_capita',
    coluna_resultado='media_provas',
    tipo_limiar='mediana'  # opções: 'mediana', 'q1', 'q3'
):
    """
    Prepara os dados para análise causal:
    - Cria variável de tratamento com base no limiar da renda per capita
    - Trata covariáveis e valores ausentes
    - Codifica variáveis categóricas
    - Padroniza variáveis numéricas

    Parâmetros:
        df (pd.DataFrame): DataFrame de entrada.
        coluna_renda (str): Nome da coluna com renda per capita.
        coluna_resultado (str): Nome da coluna com o resultado de interesse.
        tipo_limiar (str): Tipo de limiar para definir tratamento ('mediana', 'q1', 'q3').

    Retorna:
        df_clean (pd.DataFrame): DataFrame limpo com tratamento.
        X_covariates (pd.DataFrame): Covariáveis preparadas.
        covariates_list (list): Lista de nomes das covariáveis.
    """
    
    # Definir limiar
    if tipo_limiar == 'mediana':
        limiar_renda = df[coluna_renda].median()
    elif tipo_limiar == 'q1':
        limiar_renda = df[coluna_renda].quantile(0.25)
    elif tipo_limiar == 'q3':
        limiar_renda = df[coluna_renda].quantile(0.75)
    else:
        raise ValueError("tipo_limiar deve ser 'mediana', 'q1' ou 'q3'")

    print(f"Limiar de renda ({tipo_limiar}) utilizado: R$ {limiar_renda:.2f}")

    # Criar variável de tratamento
    df['tratamento'] = (df[coluna_renda] > limiar_renda).astype(int)

    # Covariáveis
    # nivel_educacional_pais é escala ordinal 0–5: tratada como numérica (sem OHE)
    cat_vars = ['sexo', 'cor_raca']
    num_vars = ['faixa_etaria', 'qtd_pessoas_moram_residencia', 'nivel_educacional_pais']

    # Tratar valores ausentes
    missing_values = df[cat_vars + num_vars + [coluna_resultado, 'tratamento']].isnull().sum()
    print("Valores ausentes por variável:")
    print(missing_values)

    df_clean = df.dropna(subset=[coluna_resultado, 'tratamento'] + cat_vars + num_vars)
    print(f"Tamanho do DataFrame após remoção de valores ausentes: {len(df_clean)} (de {len(df)})")

    # Codificar variáveis categóricas
    # Categoria de referência para cor_raca = 'branca' (convenção da literatura brasileira)
    # Ordem explícita: 'branca' primeiro → dropada com drop='first'
    TODAS_COR_RACA = ['branca', 'amarela', 'indigena',
                      'nao_dispoe_informacao', 'nao_informado', 'parda', 'preta']
    cor_raca_presentes = [c for c in TODAS_COR_RACA if c in df_clean['cor_raca'].unique()]
    sexo_cats = sorted(df_clean['sexo'].unique())

    try:
        encoder = OneHotEncoder(
            categories=[sexo_cats, cor_raca_presentes],
            drop='first',
            sparse_output=False
        )
    except TypeError:
        encoder = OneHotEncoder(
            categories=[sexo_cats, cor_raca_presentes],
            drop='first',
            sparse=False
        )

    encoded_cats = encoder.fit_transform(df_clean[cat_vars])

    encoded_feature_names = []
    for i, feature in enumerate(cat_vars):
        categories = encoder.categories_[i][1:]  # Exclui a primeira (referência)
        encoded_feature_names.extend([f"{feature}_{cat}" for cat in categories])

    encoded_df = pd.DataFrame(encoded_cats, columns=encoded_feature_names, index=df_clean.index)

    # Variáveis numéricas exportadas sem padronização (valores brutos)
    # Nota: StandardScaler omitido intencionalmente — distorceria diagnósticos de balanço (ASMD)
    num_df = df_clean[num_vars].copy()

    # Combinar todas as covariáveis
    X_covariates = pd.concat([num_df, encoded_df], axis=1)
    covariates_list = X_covariates.columns.tolist()

    print(f"Covariáveis finais: {covariates_list}")

    return df_clean, X_covariates, covariates_list