function [C, n, A_individual] = calcular_cobertura(ind, p, grade)
% CALCULAR_COBERTURA  Fracao da regiao coberta pela uniao das antenas ativas.
%   C            fracao (0..1) da area do quadrado coberta por pelo menos
%                uma antena. Como cada ponto da grade conta uma unica vez,
%                sobreposicoes nao sao contadas em dobro e a parte do
%                circulo fora do quadrado e ignorada.
%   n            numero de antenas ativas
%   A_individual area (km^2) de cada antena ativa dentro da regiao, sem
%                descontar sobreposicao (usada para medir a sobreposicao)
M = p.max_antenas;
x = ind(1:M);  y = ind(M+1:2*M);  a = ind(2*M+1:3*M) > 0.5;
idx = find(a);
n = numel(idx);
r2 = p.raio^2;
coberto = false(size(grade.x));
A_individual = zeros(1, n);
for j = 1:n
    dentro = (grade.x - x(idx(j))).^2 + (grade.y - y(idx(j))).^2 <= r2;
    coberto = coberto | dentro;
    A_individual(j) = mean(dentro) * grade.L^2;
end
C = mean(coberto);
end
