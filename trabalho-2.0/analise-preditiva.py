import pandas as pd
import numpy as np
from sklearn.linear_model import LinearRegression
from sklearn.metrics import r2_score

# 1. Carregar a base de dados
print("Carregando base de dados da LASC...")
try:
    df = pd.read_csv("dados/telemetria_foguetes_lasc.csv")
except FileNotFoundError:
    # Caso o caminho seja relativo à raiz do projeto
    df = pd.read_csv("telemetria_foguetes_lasc.csv")

features = [
    "massa_estrutura_g",
    "massa_propelente_g",
    "velocidade_vento_kmh",
    "angulo_lancamento_graus",
]
target = "apogeu_atingido_m"

X = df[features]
y = df[target]

# 2. Treinar o modelo de Regressão Múltipla
modelo = LinearRegression()
modelo.fit(X, y)
y_pred = modelo.predict(X)

r2 = r2_score(y, y_pred)

# 3. Exibir a fórmula mágica para usar no Prolog
print("\n" + "=" * 50)
print("   EQUAÇÃO MULTIVARIÁVEL PARA O PROLOG")
print("=" * 50)
print(f"R² (Precisão do Modelo): {r2 * 100:.2f}%\n")
print("Copie os valores abaixo para o seu arquivo 'sistema.pl':")
print(f"Intercepto (B0): {modelo.intercept_:.4f}")
for col, coef in zip(features, modelo.coef_):
    print(f"Peso para {col}: {coef:.4f}")
print("=" * 50)
