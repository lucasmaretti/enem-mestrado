import os
import pandas as pd
from sklearn.model_selection import train_test_split

def load_and_split_data(test_size=0.2, random_state=42):
    """
    Carrega os dados a partir do arquivo parquet especificado na variável de ambiente 'PARQUET_FILE_PATH'
    e separa o conjunto de dados em treino (para EDA) e teste.

    Args:
        test_size (float): Proporção do conjunto de teste (default é 0.2).
        random_state (int): Semente para a aleatoriedade na divisão (default é 42).

    Returns:
        df_enem (pd.DataFrame): Conjunto de dados para análise exploratória (treino).
        test_df (pd.DataFrame): Conjunto de dados de teste.
    """
    processed_file_path = os.getenv('PARQUET_FILE_PATH')
    if not processed_file_path:
        raise ValueError("Variável de ambiente 'PARQUET_FILE_PATH' não está definida.")
    
    df = pd.read_parquet(processed_file_path)
    df_enem, test_df = train_test_split(df, test_size=test_size, random_state=random_state)
    
    return df_enem, test_df
