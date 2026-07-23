import sys
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.linear_model import LinearRegression
from sklearn.preprocessing import PolynomialFeatures

# 1. Recebe parâmetros do Prolog
# Exemplo de chamada: python3 renderizador.py '500m' 550 3000 300 10 85
try:
    cat_alvo = sys.argv[1]
    apogeu_sim = float(sys.argv[2])
    foguete_atual = {
        "massa_estrutura_g": float(sys.argv[3]),
        "massa_propelente_g": float(sys.argv[4]),
        "velocidade_vento_kmh": float(sys.argv[5]),
        "angulo_lancamento_graus": float(sys.argv[6]),
    }
except IndexError:
    print("Erro: Parâmetros insuficientes.")
    sys.exit(1)

# 2. Carrega e filtra dados
df = pd.read_csv("dados/telemetria_foguetes_lasc.csv")
df_filtrado = df[df["categoria_alvo"] == cat_alvo]

if df_filtrado.empty:
    print(
        f"ERRO: Nenhuma categoria '{cat_alvo}' encontrada. Escolha entre: {df['categoria_alvo'].unique()}"
    )
    sys.exit(1)

colunas_x = [
    "massa_estrutura_g",
    "massa_propelente_g",
    "velocidade_vento_kmh",
    "angulo_lancamento_graus",
]
coluna_y = "apogeu_atingido_m"

# 3. Plotagem
fig, axes = plt.subplots(3, 4, figsize=(20, 12))
fig.suptitle(f"Análise Técnica: Categoria {cat_alvo}", fontsize=16)

for i, col in enumerate(colunas_x):
    X = df_filtrado[[col]].values
    y = df_filtrado[coluna_y].values

    # Linha 1: Dados Brutos
    axes[0, i].scatter(X, y, alpha=0.5)
    axes[0, i].set_title(f"Dispersão: {col}")

    # Linha 2: Curva Física (Quadrática)
    poly = PolynomialFeatures(degree=2)
    X_poly = poly.fit_transform(X)
    model_poly = LinearRegression().fit(X_poly, y)
    x_range = np.linspace(X.min(), X.max(), 100).reshape(-1, 1)
    axes[1, i].plot(
        x_range,
        model_poly.predict(poly.transform(x_range)),
        color="green",
        label="Tendência Quadrática",
    )
    axes[1, i].legend()

    # Linha 3: Linearização e Predição
    sns.regplot(
        x=col, y=coluna_y, data=df_filtrado, ax=axes[2, i], line_kws={"color": "black"}
    )
    axes[2, i].scatter(
        foguete_atual[col], apogeu_sim, color="red", s=150, zorder=10, marker="*"
    )

plt.tight_layout(rect=[0, 0.03, 1, 0.95])
plt.show()
