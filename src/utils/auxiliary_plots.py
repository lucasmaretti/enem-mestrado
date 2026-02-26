import pandas as pd
import numpy as np
from matplotlib import pyplot as plt
import geopandas as gpd
from shapely import wkt
import seaborn as sns
import plotly.express as px


def plot_grouped_bar_chart_plotly(df, group_by_column1, group_by_column2, hue_column):
    # Criar uma cópia do dataframe para evitar modificações no original
    df_copy = df.copy()

    # Mapear 'F' para 'Feminino' e 'M' para 'Masculino'
    df_copy[group_by_column2] = df_copy[group_by_column2].map({'F': 'Feminino', 'M': 'Masculino'})

    # Creating a grouped DataFrame
    grouped_df = df_copy.groupby([group_by_column1, group_by_column2, hue_column]).size().reset_index(name='count')
    
    # Calculando o percentual
    total_counts = grouped_df.groupby([group_by_column1, group_by_column2])['count'].transform('sum')
    grouped_df['percent'] = (grouped_df['count'] / total_counts * 100).round(2).astype(str) + '%'
    
    fig = px.bar(
        grouped_df, 
        x=group_by_column1, 
        y='count', 
        color=hue_column, 
        hover_data=['percent'],  # Adiciona a porcentagem ao hover
        facet_row=group_by_column2,
        category_orders={group_by_column1: sorted(grouped_df[group_by_column1].unique()), hue_column: sorted(grouped_df[hue_column].unique())},
        height=400 * len(grouped_df[group_by_column2].unique()),  # Adjust height based on number of facets
        title='Distribuição por Sexo, Estado (UF), e Raça'
    )
    
    fig.update_layout(
        title={'text': 'Distribuição por Sexo, Estado (UF), e Raça', 'x':0.5, 'xanchor': 'center'},
        xaxis_title=group_by_column1.capitalize(),
        yaxis_title='Contagem',
        legend_title=hue_column.capitalize()
    )
    
    fig.for_each_annotation(lambda a: a.update(text=a.text.split("=")[-1].capitalize()))  # Clean facet labels
    
    
    fig.show()


def plot_bar_chart(df, column):
    # Group by the column and count occurrences
    grouped_df = df[column].value_counts().reset_index()
    grouped_df.columns = [column, 'Count']
    
    # Create a bar plot with Plotly
    fig = px.bar(grouped_df, x=column, y='Count', title=f'Distribuição da variável {column.capitalize()}',
                 labels={column: column.capitalize(), 'Count': 'Count'},
                 color_discrete_sequence=px.colors.sequential.Viridis)
    
    # Update layout for better appearance
    fig.update_layout(
        xaxis_title=column.capitalize(),
        yaxis_title='Contagem',
        title={'font': {'size': 14}},
        xaxis={'tickangle': 45},
        legend_title_text=''
    )
    
    # Show the plot
    fig.show()


def plot_enem_heatmap(df_enem, shapefile_path, colormap='coolwarm', figsize=(15, 10)):
    """
    Plota um mapa de calor com a média das notas do ENEM por estado.
    
    Parâmetros:
      df_enem: DataFrame contendo os dados do ENEM. Deve ter as colunas 'uf_escola' e 'media_provas'.
      shapefile_path: Caminho para o arquivo CSV contendo o shapefile dos estados. 
                      O arquivo deve ter, no mínimo, as colunas 'sigla_uf', 'geometria'.
      colormap: Colormap a ser utilizado no plot (padrão: 'coolwarm').
      figsize: Tamanho da figura do plot (padrão: (15, 10)).
    
    Retorna:
      Exibe o plot gerado.
    """
    # Agrupar por estado e calcular a média das notas
    df_notas_uf = df_enem.groupby('uf_escola')['media_provas'].mean().sort_values(ascending=True).reset_index()
    
    # Carregar o shapefile dos estados
    df_shapefile = pd.read_csv(shapefile_path)
    
    # Mesclar os dados das médias com os dados do shapefile
    df_merged = df_shapefile.merge(df_notas_uf, left_on='sigla_uf', right_on='uf_escola')
    
    # Converter a coluna de geometria para objetos geométricos
    df_merged['geometry'] = df_merged['geometria'].apply(wkt.loads)
    
    # Converter para GeoDataFrame
    gdf = gpd.GeoDataFrame(df_merged, geometry='geometry')
    
    # Criar a figura e os eixos para o plot
    fig, ax = plt.subplots(1, 1, figsize=figsize)
    
    # Plotar o GeoDataFrame com o colormap escolhido
    gdf.plot(column='media_provas', cmap=colormap, linewidth=0.8, ax=ax, edgecolor='0.8', legend=True)
    
    # Adicionar título
    ax.set_title('Média das Notas do ENEM por Estado', fontdict={'fontsize': '20', 'fontweight': '3'})
    
    # Remover os eixos
    ax.axis('off')
    
    # Adicionar etiquetas com os estados
    for idx, row in gdf.iterrows():
        plt.annotate(
            text=row['uf_escola'], 
            xy=(row['geometry'].centroid.x, row['geometry'].centroid.y),
            horizontalalignment='center', 
            fontsize=8, 
            color='black'
        )
    
    plt.show()

def plot_xgboost_feature_importance(xgb_model, preprocessor_instance, top_n=10, figsize=(12, 8), save_path=None):
    """
    Extrai e visualiza a importância das features de um modelo XGBoost, usando a classe ENEMPreprocessor
    
    Args:
        xgb_model: Modelo XGBoost treinado
        preprocessor_instance: Instância da classe ENEMPreprocessor já utilizada para processar os dados
        top_n: Número de top features a serem exibidas
        figsize: Tamanho da figura (tupla de largura, altura)
        save_path: Caminho para salvar a figura (opcional)
        
    Returns:
        DataFrame com todas as features e suas importâncias
    """
    
    # Verificar se o preprocessor foi inicializado
    if not preprocessor_instance.preprocessor:
        raise ValueError("Preprocessor não foi inicializado. Execute process() primeiro.")
    
    # Obter feature names usando o método implementado na classe
    try:
        all_feature_names = preprocessor_instance.get_feature_names()
    except:
        # Fallback caso o método falhe
        # Extraindo os nomes das colunas numéricas
        numerical_feature_names = preprocessor_instance.numerical_features.tolist()
        
        # Extraindo os nomes das colunas categóricas após o One-Hot Encoding
        ohe_categories = preprocessor_instance.preprocessor.named_transformers_['cat'].categories_
        
        # Criando os nomes das colunas One-Hot Encoded
        categorical_feature_names = []
        categorical_features = preprocessor_instance.categorical_features
        
        for feature, categories in zip(categorical_features, ohe_categories):
            categorical_feature_names += [f"{feature}_{category}" for category in categories[1:]]  # Excluindo a primeira categoria (drop='first')
        
        # Combinando os nomes numéricos com os categóricos
        all_feature_names = numerical_feature_names + categorical_feature_names
    
    # Verificar se o número de features corresponde ao esperado pelo modelo
    if len(all_feature_names) != len(xgb_model.feature_importances_):
        print(f"Aviso: Número de nomes de features ({len(all_feature_names)}) não corresponde ao número de importâncias ({len(xgb_model.feature_importances_)})")
        # Criar nomes genéricos se necessário
        all_feature_names = [f"feature_{i}" for i in range(len(xgb_model.feature_importances_))]
    
    # Obtendo a importância das variáveis do modelo XGBoost
    feature_importances = xgb_model.feature_importances_
    
    # Criando o DataFrame com as features e suas importâncias
    features_df = pd.DataFrame({
        'Feature': all_feature_names,
        'Importance': feature_importances
    })
    
    # Ordenando pela importância
    features_df = features_df.sort_values(by='Importance', ascending=False)
    
    # Exibindo as top_n variáveis mais importantes
    print(f"Top {top_n} Features by Importance:")
    print(features_df.head(top_n))
    
    # Plotando as importâncias das variáveis
    plt.figure(figsize=figsize)
    
    # Limitando para as top_n features
    plot_df = features_df.head(top_n).copy()
    
    # Inverter a ordem para que a mais importante fique no topo
    plot_df = plot_df.iloc[::-1]
    
    # Criar o gráfico de barras horizontais
    ax = sns.barplot(x='Importance', y='Feature', data=plot_df, palette='viridis')
    
    # Adicionar as importâncias como texto no final de cada barra
    for i, v in enumerate(plot_df['Importance']):
        ax.text(v + 0.001, i, f'{v:.4f}', va='center')
    
    plt.title(f'Top {top_n} Features by Importance - XGBoost', fontsize=14, fontweight='bold')
    plt.xlabel('Feature Importance', fontsize=12)
    plt.ylabel('Feature', fontsize=12)
    plt.tight_layout()
    
    # Salvar a figura se um caminho for fornecido
    if save_path:
        plt.savefig(save_path, dpi=300, bbox_inches='tight')
    
    plt.show()
    
    return features_df
