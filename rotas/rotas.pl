% ==============================================================================
% 1. BASE DE CONHECIMENTO (FATOS)
% ==============================================================================

% Cidades cadastradas no sistema
cidade(joao_pessoa).
cidade(recife).
cidade(campina_grande).
cidade(guarabira).
cidade(patos).
cidade(sousa).
cidade(cajazeiras).
cidade(caruaru).
cidade(garanhuns).
cidade(maceio).
cidade(aracaju).
cidade(salvador).
cidade(natal).
cidade(fortaleza). % Cidade propositalmente isolada para testes.

% Estradas registradas (Origem, Destino, Distância em km)
estrada(joao_pessoa, recife, 120).
estrada(joao_pessoa, campina_grande, 130).
estrada(joao_pessoa, guarabira, 90).
estrada(joao_pessoa, natal, 185).
estrada(campina_grande, guarabira, 55).
estrada(campina_grande, patos, 150).
estrada(campina_grande, caruaru, 100).
estrada(recife, caruaru, 135).
estrada(recife, garanhuns, 230).
estrada(recife, natal, 290).
estrada(caruaru, garanhuns, 100).
estrada(garanhuns, maceio, 200).
estrada(recife, maceio, 260).
estrada(maceio, aracaju, 290).
estrada(aracaju, salvador, 356).
estrada(patos, sousa, 180).
estrada(sousa, cajazeiras, 90).


% ==============================================================================
% 2. REGRAS DE CONEXÃO E NAVEGAÇÃO
% ==============================================================================

% Permite percorrer as estradas em ambos os sentidos (mão dupla)
conecta(X, Y, Distancia) :- estrada(X, Y, Distancia); estrada(Y, X, Distancia).

% Verifica se há ligação direta entre duas cidades
rota_direta(X, Y) :- conecta(X, Y, _).
distancia_direta(X, Y, Distancia) :- conecta(X, Y, Distancia).


% ==============================================================================
% 3. BUSCA RECURSIVA DE CAMINHOS
% ==============================================================================

% Ponto de entrada público para encontrar um caminho
caminho(Origem, Destino, Caminho, DistanciaTotal) :-
    percurso(Origem, Destino, [Origem], CaminhoInvertido, DistanciaTotal),
    reverse(CaminhoInvertido, Caminho).

% Caso Base: Chegamos ao destino!
percurso(Destino, Destino, Visitados, Visitados, 0).

% Caso Recursivo: Avança para uma cidade vizinha ainda não visitada
percurso(Atual, Destino, Visitados, CaminhoFinal, DistanciaTotal) :-
    conecta(Atual, Proxima, DistPasso),
    \+ member(Proxima, Visitados), % Evita ciclos infinitos
    percurso(Proxima, Destino, [Proxima|Visitados], CaminhoFinal, DistRestante),
    DistanciaTotal is DistPasso + DistRestante.


% ==============================================================================
% 4. CONSULTAS AVANÇADAS (TODAS AS ROTAS, MENOR CAMINHO E ALCANÇÁVEIS)
% ==============================================================================

% Retorna uma lista com todas as rotas possíveis entre Origem e Destino
todos_caminhos(Origem, Destino, ListaDeCaminhos) :-
    findall(Caminho-Distancia,
            caminho(Origem, Destino, Caminho, Distancia),
            ListaDeCaminhos).

% Encontra o caminho com a menor distância
menor_caminho(Origem, Destino, MelhorCaminho, MelhorDistancia) :-
    aggregate_all(min(Dist, Cam), caminho(Origem, Destino, Cam, Dist), min(MelhorDistancia, MelhorCaminho)).

% Verifica se existe ao menos um caminho entre as cidades
existe_rota(Origem, Destino) :-
    once(caminho(Origem, Destino, _, _)).

% Coleta todas as cidades que possuem caminho a partir de uma Origem
cidades_alcancaveis(Origem, Alcancaveis) :-
    setof(Destino, caminho_valido(Origem, Destino), Alcancaveis), !.
cidades_alcancaveis(_, []). % Se não alcançar nenhuma, retorna lista vazia.

% Regra auxiliar para filtrar destinos válidos
caminho_valido(Origem, Destino) :-
    caminho(Origem, Destino, _, _),
    Origem \== Destino.


% ==============================================================================
% 5. INTERFACE E IMPRESSÃO DE RESULTADOS
% ==============================================================================

% Imprime o caminho com setas entre as cidades
imprimir_caminho([Cidade]) :- !, write(Cidade).
imprimir_caminho([Cidade|Resto]) :-
    format("~w -> ", [Cidade]),
    imprimir_caminho(Resto).

% Validações e busca amigável (Dividida em Cláusulas Idiomáticas do Prolog)
buscar_rota(Origem, _) :-
    \+ cidade(Origem), !,
    format("Erro: a cidade '~w' nao existe na base de conhecimento.~n", [Origem]).

buscar_rota(_, Destino) :-
    \+ cidade(Destino), !,
    format("Erro: a cidade '~w' nao existe na base de conhecimento.~n", [Destino]).

buscar_rota(Origem, Origem) :- !,
    format("Voce ja esta em ~w.~n", [Origem]).

buscar_rota(Origem, Destino) :-
    menor_caminho(Origem, Destino, Caminho, Distancia), !,
    format("Rota encontrada de ~w para ~w:~n  ", [Origem, Destino]),
    imprimir_caminho(Caminho), nl,
    format("Distancia total: ~w km~n", [Distancia]).

buscar_rota(Origem, Destino) :-
    format("Nao existe nenhuma rota possivel entre ~w e ~w.~n", [Origem, Destino]).


% ==============================================================================
% 6. MENU INTERATIVO E BATERIA DE TESTES
% ==============================================================================

main :-
    nl, writeln('=== Navegador de Rotas ==='),
    menu_loop.

menu_loop :-
    nl,
    writeln('1. Buscar a rota mais curta entre duas cidades'),
    writeln('2. Listar todas as cidades cadastradas'),
    writeln('3. Listar todas as rotas possiveis entre duas cidades'),
    writeln('4. Sair'),
    write('Escolha uma opcao: '),
    read(Opcao),
    processar_opcao(Opcao).

processar_opcao(1) :- !,
    write('Cidade de origem (ex: recife.): '), read(Origem),
    write('Cidade de destino: '), read(Destino),
    buscar_rota(Origem, Destino),
    menu_loop.

processar_opcao(2) :- !,
    writeln('Cidades disponiveis:'),
    forall(cidade(C), format("  - ~w~n", [C])),
    menu_loop.

processar_opcao(3) :- !,
    write('Cidade de origem: '), read(Origem),
    write('Cidade de destino: '), read(Destino),
    mostrar_todas_rotas(Origem, Destino),
    menu_loop.

processar_opcao(4) :- !,
    writeln('Encerrando o Navegador de Rotas. Ate mais!').

processar_opcao(_) :-
    writeln('Opcao invalida, tente novamente.'),
    menu_loop.

% Mostra todas as rotas encontradas
mostrar_todas_rotas(Origem, Destino) :-
    cidade(Origem), cidade(Destino),
    todos_caminhos(Origem, Destino, Rotas),
    Rotas \= [], !,
    forall(member(Cam-Dist, Rotas),
           (write('  '), imprimir_caminho(Cam), format(" (~w km)~n", [Dist]))).

mostrar_todas_rotas(Origem, Destino) :-
    format("Nenhuma rota encontrada ou cidade invalida entre ~w e ~w.~n", [Origem, Destino]).

% Suíte de testes automáticos
testes :-
    nl, writeln('========== TESTES DO NAVEGADOR DE ROTAS =========='), nl,
    
    writeln('[Teste 1] Rota direta existente (joao_pessoa -> recife):'),
    buscar_rota(joao_pessoa, recife), nl,

    writeln('[Teste 2] Rota com conexoes (joao_pessoa -> salvador):'),
    buscar_rota(joao_pessoa, salvador), nl,

    writeln('[Teste 3] Menor caminho entre varias opcoes (joao_pessoa -> maceio):'),
    buscar_rota(joao_pessoa, maceio), nl,

    writeln('[Teste 4 - NEGATIVO] Cidade isolada no grafo (joao_pessoa -> fortaleza):'),
    buscar_rota(joao_pessoa, fortaleza), nl,

    writeln('[Teste 5 - NEGATIVO] Cidade inexistente na base (joao_pessoa -> brasilia):'),
    buscar_rota(joao_pessoa, brasilia), nl,

    writeln('[Teste 6] Origem igual ao destino (recife -> recife):'),
    buscar_rota(recife, recife), nl,

    writeln('[Teste 7] Cidades alcancaveis a partir de joao_pessoa:'),
    cidades_alcancaveis(joao_pessoa, Alcancaveis),
    format("  ~w~n~n", [Alcancaveis]),

    writeln('========== FIM DOS TESTES ==========').

% Mensagem exibida ao carregar o arquivo no SWI-Prolog
:- initialization(mensagem_inicial).
mensagem_inicial :-
    nl, writeln('Navegador de Rotas carregado com sucesso!'),
    writeln('Digite "testes." para rodar os testes automaticos'),
    writeln('ou "main." para abrir o menu interativo.').
