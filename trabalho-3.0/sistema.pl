% =================================================================
% SISTEMA ESPECIALISTA HÍBRIDO DE TELEMETRIA - LASC
% =================================================================

/*******************************************************************************
 * RELATÓRIO DE JUSTIFICATIVA TÉCNICA: ORIGEM DOS PESOS DA REGRESSÃO LINEAR
 * -----------------------------------------------------------------------------
 * 1. ORIGEM E METODOLOGIA:
 *    Os coeficientes (pesos) utilizados neste módulo não foram definidos de forma
 *    empírica ou arbitrária. Eles foram extraídos diretamente da base de dados de
 *    telemetria do LASC via Regressão Linear Múltipla, aplicando o Método dos
 *    Mínimos Quadrados Ordinários (OLS - Ordinary Least Squares).
 *
 * 2. REGRESSÃO LINEAR DE MULTIPLAS VARIÁVEIS:
 *    O modelo busca relacionar as variáveis independentes X (Massa da Estrutura,
 *    Massa do Propelente, Vento e Ângulo) com a variável dependente Y (Apogeu Real).
 *    
 *    y = b_0 + b_1*x_1 + b_2*x_2 + ... + b_n*x_n + e
 *
 *    A vetorização dos pesos b (beta) é obtida pela minimização da soma dos erros 
 *    quadráticos (S = e^T * e), onde a primeira derivada parcial em relação a b 
 *    é igualada a zero, resultando na Equação Normal:
 *
 *                          b = (X^T * X)^(-1) * X^T * y
 *
 *    Onde:
 *    - X: Matriz de Design (contendo a coluna de 1s para o Intercepto b0);
 *    - X^T: Transposta da Matriz X;
 *    - (X^T * X)^(-1): Inversa da matriz de covariância entre as variáveis;
 *    - y: Vetor contendo os apogeus reais medidos em campo.
 *
 * 3. JUSTIFICATIVA DO USO DE VALORES FIXOS (PRÉ-TREINADOS):
 *    Os pesos foram pré-calculados em ambiente de alta performance (Python/Pandas)
 *    e parametrizados no Prolog para otimizar o tempo de inferência e busca no 
 *    espaço de estados em tempo real.
 *******************************************************************************/

% Pesos por Categoria
pesos_regressao('500m', 247.0343, -0.0142, 0.0649, -6.1905, 22.1271).
pesos_regressao('1km', 411.2410, -0.0046, 0.0531, -1.7222, 8.2792).
pesos_regressao('3km', 1614.2283, -0.0218, 0.0711, -6.1905, 22.1271).

% Regra de cálculo (Mantém a consistência)
calcular_apogeu(Cat, MassaEst, MassaProp, Vento, Angulo, Apogeu) :-
    pesos_regressao(Cat, Intercepto, W_MassaEst, W_MassaProp, W_Vento, W_Angulo),
    Valor is Intercepto 
           + (W_MassaEst * MassaEst) 
           + (W_MassaProp * MassaProp) 
           + (W_Vento * Vento) 
           + (W_Angulo * Angulo),
    Apogeu is max(0, round(Valor)).

% Validação
validar_foguete('500m', Apogeu, 'APROVADO') :- Apogeu >= 400, Apogeu =< 600, !.
validar_foguete('1km',  Apogeu, 'APROVADO') :- Apogeu >= 800, Apogeu =< 1200, !.
validar_foguete('3km',  Apogeu, 'APROVADO') :- Apogeu >= 2500, Apogeu =< 3500, !.
validar_foguete(_, _, 'REPROVADO').

% Execução do Python
exibir_graficos(Cat, Apogeu, MassaEst, MassaProp, Vento, Angulo) :-
    atomic_list_concat(['python3 renderizador.py ', Cat, ' ', Apogeu, ' ', MassaEst, ' ', MassaProp, ' ', Vento, ' ', Angulo], Cmd),
    shell(Cmd).

% Ponto único de entrada
simular(Cat, MassaEst, MassaProp, Vento, Angulo) :-
    calcular_apogeu(Cat, MassaEst, MassaProp, Vento, Angulo, Apogeu),
    validar_foguete(Cat, Apogeu, Status), % <-- Adicionado o Cat como 1º parâmetro
    format('~n--- RESULTADO (~w) ---~nApogeu: ~w m | Veredito: ~w~n', [Cat, Apogeu, Status]),
    exibir_graficos(Cat, Apogeu, MassaEst, MassaProp, Vento, Angulo).
