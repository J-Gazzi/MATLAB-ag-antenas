function p = config_ag(area)
% CONFIG_AG  Parametros do problema e do Algoritmo Genetico.
%   Todos os parametros configuraveis ficam concentrados aqui. Altere os
%   valores e execute main.m (ou passe uma struct modificada para
%   ag_antenas).
%   config_ag()      -> cenario do enunciado (regiao de 200 km^2)
%   config_ag(area)  -> mesmo AG para uma regiao quadrada de 'area' km^2

%% ---------------- Problema ----------------
if nargin < 1; area = 200; end
p.area_regiao   = area;                % area da regiao quadrada [km^2]
p.lado          = sqrt(p.area_regiao); % lado do quadrado [km] (~14,14 km)
p.raio          = 10;                  % raio de cobertura de cada antena [km] (diametro 20 km)
p.max_antenas   = 5;                   % numero maximo de antenas

%% ---------------- Funcao fitness ----------------
% F = C - w * n
%   C = fracao da regiao coberta (0 a 1), ja descontando sobreposicoes e
%       a parte dos circulos que cai fora da regiao
%   n = numero de antenas ativas
%   w = custo de cada antena, em fracao da area da regiao.
% Com w = 0.02, uma antena so "vale a pena" se acrescentar mais de 2% da
% regiao (4 km^2) de cobertura nova. Ver README para a justificativa.
p.peso_antena   = 0.02;

%% ---------------- Calculo de area ----------------
% A area e calculada numa grade regular de pontos (centros de celulas).
% Cada ponto coberto por >= 1 antena conta uma unica vez, o que desconta
% automaticamente as sobreposicoes e o que fica fora do quadrado.
p.resolucao       = 200;   % pontos por lado durante a evolucao (200x200)
p.resolucao_final = 1000;  % pontos por lado na avaliacao final (1000x1000)

%% ---------------- Algoritmo Genetico ----------------
p.tam_pop          = 60;     % tamanho da populacao
p.num_geracoes     = 150;    % numero de geracoes
p.taxa_cruzamento  = 0.85;   % probabilidade de cruzamento por par
p.tipo_cruzamento  = 'uniforme'; % 'uniforme' (troca antenas inteiras) ou 'blx'
p.alfa_blx         = 0.3;    % parametro do cruzamento BLX-alfa
p.taxa_mutacao     = 0.10;   % prob. de mutar cada coordenada (x ou y)
p.taxa_mut_ativa   = 0.05;   % prob. de ligar/desligar cada antena
p.sigma_ini        = 0.15;   % desvio da mutacao gaussiana no inicio (fracao do lado)
p.sigma_fim        = 0.01;   % desvio da mutacao gaussiana no fim   (fracao do lado)
p.tam_torneio      = 3;      % tamanho do torneio na selecao
p.num_elite        = 2;      % individuos copiados sem alteracao (elitismo)
p.prob_ativa_ini   = 0.5;    % prob. de cada antena nascer ativa

%% ---------------- Experimentos ----------------
p.num_execucoes = 10;    % execucoes independentes em main.m
p.semente_base  = 2026;  % semente da execucao e = semente_base + e
p.mostrar       = true;  % imprime progresso no console
p.animar        = false; % desenha a evolucao em tempo real (demo_animacao.m)
p.passo_anim    = 2;     % redesenha a cada passo_anim geracoes
p.pasta_saida   = 'resultados';
end
