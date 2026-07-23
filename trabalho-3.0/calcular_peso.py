import numpy as np
import pandas as pd

# 1. CARREGAR O BANCO DE DADOS
NOME_ARQUIVO = "dados/telemetria_foguetes_lasc.csv"

try:
    df = pd.read_csv(NOME_ARQUIVO)
    print(f"✓ Arquivo '{NOME_ARQUIVO}' carregado com sucesso!\n")
except FileNotFoundError:
    print(f"X Erro: O arquivo '{NOME_ARQUIVO}' não foi encontrado nesta pasta.")
    exit()


# Função para calcular os pesos de uma categoria específica
def calcular_pesos_categoria(df_cat, nome_categoria):
    # Seleciona o Vetor y (Apogeu Real)
    y = df_cat["apogeu_atingido_m"].values.reshape(-1, 1)

    # Seleciona a Matriz X de características
    X_dados = df_cat[
        [
            "massa_estrutura_g",
            "massa_propelente_g",
            "velocidade_vento_kmh",
            "angulo_lancamento_graus",
        ]
    ].values

    # Adiciona a coluna de 1s na frente para o Intercepto (b0)
    coluna_uns = np.ones((len(df_cat), 1))
    X = np.hstack([coluna_uns, X_dados])

    # --- EQUAÇÃO NORMAL: b = (X^T * X)^(-1) * X^T * y ---
    Xt = X.T
    XtX = np.matmul(Xt, X)
    XtX_inversa = np.linalg.inv(XtX)
    Xty = np.matmul(Xt, y)

    # Vetor final de coeficientes
    b = np.matmul(XtX_inversa, Xty)

    # Extração dos valores
    b0, b1, b2, b3, b4 = (
        b[0][0],
        b[1][0],
        b[2][0],
        b[3][0],
        b[4][0],
    )

    print(f"--- PESOS DESCOBERTOS PARA CATEGORIA: {nome_categoria} ---")
    print(f"b0 (Intercepto)       : {b0:10.4f}")
    print(f"b1 (Massa Estrutura)  : {b1:10.4f}")
    print(f"b2 (Massa Propelente) : {b2:10.4f}")
    print(f"b3 (Vento)            : {b3:10.4f}")
    print(f"b4 (Ângulo)           : {b4:10.4f}")

    # Imprime formatado diretamente para copiar e colar no Prolog
    print("\nRegra formatada para o Prolog:")
    print(
        f"pesos_regressao('{nome_categoria}', {b0:.4f}, {b1:.4f}, {b2:.4f}, {b3:.4f}, {b4:.4f}).\n"
    )
    print("=" * 60 + "\n")


# 2. CALCULAR PARA CADA CATEGORIA PRESENTES NO SEU CSV
categorias = df["categoria_alvo"].unique()

for cat in categorias:
    df_filtrado = df[df["categoria_alvo"] == cat]
    calcular_pesos_categoria(df_filtrado, cat)
