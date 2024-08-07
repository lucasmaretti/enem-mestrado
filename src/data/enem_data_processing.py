import os
import logging
import duckdb

# Configurar logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

# Parâmetros configuráveis
PROCESSED_FILE_PATH = os.getenv('PROCESSED_FILE_PATH', '/Users/lucasmaretti/Documents/repos/mecai/enem/data/interim/MICRODADOS_ENEM_2023.csv')
SQL_FILE_PATH = os.getenv('SQL_FILE_PATH', '/Users/lucasmaretti/Documents/repos/mecai/enem/src/data/sql/enem_2023_create_filtered_table.sql')
PARQUET_FILE_PATH = os.getenv('PARQUET_FILE_PATH', '/Users/lucasmaretti/Documents/repos/mecai/enem/data/processed/enem_2023_filtered.parquet')

def connect_to_duckdb():
    """
    Conecta-se a um banco de dados DuckDB em memória.
    """
    logging.info("Conectando ao banco de dados DuckDB.")
    return duckdb.connect()

def load_csv_to_duckdb(con, csv_path):
    """
    Carrega um arquivo CSV grande no DuckDB.
    
    Args:
        con: Conexão DuckDB.
        csv_path: Caminho para o arquivo CSV.
    """
    query = f"""
        CREATE TABLE enem_2023 AS 
        SELECT * FROM read_csv('{csv_path}', delim=';')
    """
    logging.info("Carregando dados CSV no DuckDB.")
    con.execute(query)

def execute_sql_script(con, sql_path):
    """
    Executa um script SQL a partir de um arquivo.

    Args:
        con: Conexão DuckDB.
        sql_path: Caminho para o arquivo SQL.
    """
    logging.info("Lendo o arquivo SQL.")
    with open(sql_path, 'r') as file:
        sql_script = file.read()
    
    logging.info("Executando o script SQL.")
    con.execute(sql_script)

def export_to_parquet(con, parquet_path):
    """
    Exporta uma tabela DuckDB para um arquivo Parquet.

    Args:
        con: Conexão DuckDB.
        parquet_path: Caminho para o arquivo Parquet.
    """
    logging.info("Exportando dados para Parquet.")
    con.execute(f"COPY (SELECT * FROM enem_2023_filtered) TO '{parquet_path}' (FORMAT PARQUET)")

def main():
    """
    Função principal para executar o processamento de dados.
    """
    try:
        con = connect_to_duckdb()
        load_csv_to_duckdb(con, PROCESSED_FILE_PATH)
        execute_sql_script(con, SQL_FILE_PATH)
        export_to_parquet(con, PARQUET_FILE_PATH)
        logging.info("Processamento concluído com sucesso.")
    except Exception as e:
        logging.error(f"Erro durante o processamento: {e}")

if __name__ == "__main__":
    main()
