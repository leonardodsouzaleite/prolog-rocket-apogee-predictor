% Regra para calcular o apogeu usando os coeficientes gerados pelo Python.
% (Substitua os números abaixo pelos valores gerados pelo seu analise-preditiva.py)
calcular_apogeu(MassaEst, MassaProp, Vento, Angulo, Apogeu) :-
    Intercepto = 150.42,       % Exemplo: valor B0 do Python
    W_MassaEst = -0.45,        % Exemplo: peso da massa da estrutura
    W_MassaProp = 2.15,        % Exemplo: peso do propelente
    W_Vento = -1.80,           % Exemplo: peso do vento
    W_Angulo = 5.20,           % Exemplo: peso do ângulo de lançamento
    
    % Expressão matemática da Regressão Múltipla
    ValorCalculado is Intercepto 
                    + (W_MassaEst * MassaEst) 
                    + (W_MassaProp * MassaProp) 
                    + (W_Vento * Vento) 
                    + (W_Angulo * Angulo),
    
    % Garante que o apogeu não seja negativo por erro de input
    Apogeu is max(0, round(ValorCalculado)).

% Regra de aprovação da LASC (Exemplo: apogeu precisa estar entre 800m e 1300m)
validar_foguete(Apogeu, 'APROVADO') :- 
    Apogeu >= 800, Apogeu =< 1300, !.
validar_foguete(_, 'REPROVADO').

% Desenha uma barra de caracteres de tamanho N
desenhar_barra(0) :- !.
desenhar_barra(N) :-
    N > 0,
    write('█'),
    N1 is N - 1,
    desenhar_barra(N1).

% Imprime espaços em branco para alinhar as barras
desenhar_espacos(N) :-
    N <= 0, !.
desenhar_espacos(N) :-
    write(' '),
    N1 is N - 1,
    desenhar_espacos(N1).

% Renderiza o comparativo gráfico no terminal
exibir_grafico_comparacao(Apogeu) :-
    MediaLASC = 850,
    RecordeLASC = 1500,
    
    % Fator de escala: 1 caractere representa 35 metros (ajusta o tamanho do gráfico na tela)
    Escala = 35,
    
    % Calcula o tamanho das barras de forma proporcional
    TamanhoSeu is max(1, round(Apogeu / Escala)),
    TamanhoMedia is max(1, round(MediaLASC / Escala)),
    TamanhoRec is max(1, round(RecordeLASC / Escala)),
    
    % Renderização do painel no terminal
    nl,
    write('----------------------------------------------------------------'), nl,
    write('           PAINEL DE COMPARAÇÃO DE APOGEU - LASC                '), nl,
    write('----------------------------------------------------------------'), nl,
    
    % Barra do seu foguete
    format('Seu Foguete  (~4dm) | ', [Apogeu]),
    desenhar_barra(TamanhoSeu), 
    SobraSeu is 43 - TamanhoSeu, desenhar_espacos(SobraSeu), write('|'), nl,
    
    % Barra da média histórica
    format('Média LASC   ( 850m) | ', []),
    desenhar_barra(TamanhoMedia), 
    SobraMedia is 43 - TamanhoMedia, desenhar_espacos(SobraMedia), write('|'), nl,
    
    % Barra do recorde histórico
    format('Recorde LASC (1500m) | ', []),
    desenhar_barra(TamanhoRec), 
    SobraRec is 43 - TamanhoRec, desenhar_espacos(SobraRec), write('|'), nl,
    write('----------------------------------------------------------------'), nl, !.

% Predicado principal de simulação para o usuário rodar no console do Prolog
simular(MassaEst, MassaProp, Vento, Angulo) :-
    calcular_apogeu(MassaEst, MassaProp, Vento, Angulo, Apogeu),
    validar_foguete(Apogeu, Status),
    
    nl,
    format('>>> RESULTADO DA ANÁLISE: Foguete ~w! <<<', [Status]), nl,
    format('Apogeu Estimado: ~w metros.', [Apogeu]), nl,
    
    % Plota o gráfico instantaneamente sem abrir janelas ou processos lentos
    exibir_grafico_comparacao(Apogeu).
