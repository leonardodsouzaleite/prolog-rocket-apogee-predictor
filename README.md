# 🚀 LASC - Apogee Prediction System

> **Sistema Especialista Híbrido em Prolog e Python para Validação e Predição de Apogeu Aerodinâmico de Foguetes de Alta Performance.**

Este projeto combina a inferência simbólica e a lógica declarativa do **Prolog** com o rigor estatístico e processamento numérico do **Python** para prever, validar e visualizar os resultados de apogeu de modelismo espacial universitário (LASC).

---

## 🧠 Arquitetura do Modelo

O sistema utiliza uma abordagem de **Offline Training / Online Inference**:

1. **Processamento Estatístico (Python/OLS):** A partir da base de dados histórica (`telemetria_foguetes_lasc.csv`), calcula-se a Equação Normal dos Mínimos Quadrados Ordinários ($b = (X^T X)^{-1} X^T y$) para determinar o impacto da _Massa da Estrutura_, _Massa do Propelente_, _Vento_ e _Ângulo de Lançamento_.
2. **Motor de Regras e Validação (Prolog):** O Prolog recebe a categoria do foguete (ex: `500m`, `1km`, `3km`), executa a regressão linear e valida o veredito do lançamento (`APROVADO` / `REPROVADO`) com base nos limites tolerados.
3. **Renderização Visual (Python):** O Prolog despacha os resultados para o script Python renderizar as curvas aerodinâmicas e gráficos comparativos.

---

## 📂 Estrutura do Repositório

```text
.
├── trabalho-3.0/
│   ├── dados/                         # Base histórica e CSVs de telemetria
│   ├── calcular_peso.py              # Extrator OLS para calcular os coeficientes (b)
│   ├── renderizador.py                # Script de plotagem dos gráficos dinâmicos
│   ├── sistema.pl                     # Base de conhecimento e regras em Prolog
│   └── analise-preditiva.py           # Análise de correlação multivariada
└── README.md
```
