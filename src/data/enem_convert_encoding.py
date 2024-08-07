import os
import pandas as pd
import logging

# Configurar logging
logging.basicConfig(
    level=logging.INFO, 
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler("file_conversion.log"),
        logging.StreamHandler()
    ]
)

def read_csv(input_file_path, encoding='ISO-8859-1', sep=';'):
    """
    Lê um arquivo CSV com a codificação especificada.

    Args:
        input_file_path (str): Caminho para o arquivo de entrada.
        encoding (str): Codificação do arquivo de entrada. Padrão é 'ISO-8859-1'.
        sep (str): Separador de campos no arquivo CSV. Padrão é ';'.

    Returns:
        pd.DataFrame: DataFrame contendo os dados lidos do arquivo CSV.
    """
    try:
        logging.info(f"Lendo arquivo CSV de {input_file_path} com codificação {encoding}.")
        return pd.read_csv(input_file_path, encoding=encoding, sep=sep)
    except Exception as e:
        logging.error(f"Erro ao ler o arquivo CSV: {e}")
        raise

def write_csv(df, output_file_path, encoding='utf-8', sep=';'):
    """
    Escreve um DataFrame em um arquivo CSV com a codificação especificada.

    Args:
        df (pd.DataFrame): DataFrame a ser escrito no arquivo CSV.
        output_file_path (str): Caminho para o arquivo de saída.
        encoding (str): Codificação do arquivo de saída. Padrão é 'utf-8'.
        sep (str): Separador de campos no arquivo CSV. Padrão é ';'.
    """
    try:
        logging.info(f"Escrevendo DataFrame em {output_file_path} com codificação {encoding}.")
        df.to_csv(output_file_path, encoding=encoding, index=False, sep=sep)
    except Exception as e:
        logging.error(f"Erro ao escrever o arquivo CSV: {e}")
        raise

def main():
    # Parâmetros configuráveis
    input_file_path = os.getenv('INPUT_FILE_PATH', '/Users/lucasmaretti/Documents/repos/mecai/enem/data/raw/microdados_enem_2023/DADOS/MICRODADOS_ENEM_2023.csv')
    output_file_path = os.getenv('OUTPUT_FILE_PATH', '/Users/lucasmaretti/Documents/repos/mecai/enem/data/processed/MICRODADOS_ENEM_2023.csv')

    try:
        df = read_csv(input_file_path)
        write_csv(df, output_file_path)
        logging.info("Conversão de arquivo concluída com sucesso.")
    except Exception as e:
        logging.error(f"Erro durante a conversão do arquivo: {e}")

if __name__ == "__main__":
    main()
