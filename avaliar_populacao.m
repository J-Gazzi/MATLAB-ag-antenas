function [fit, cob, nant] = avaliar_populacao(pop, p, grade)
% AVALIAR_POPULACAO  Calcula o fitness de todos os individuos.
%   F = C - w*n   (ver config_ag.m e README)
N = size(pop, 1);
fit = zeros(N,1); cob = zeros(N,1); nant = zeros(N,1);
for i = 1:N
    [cob(i), nant(i)] = calcular_cobertura(pop(i,:), p, grade);
    fit(i) = cob(i) - p.peso_antena * nant(i);
end
end
