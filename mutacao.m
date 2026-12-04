function ind = mutacao(ind, M, L, sigma, p)
% MUTACAO
%  - Coordenadas: cada x ou y sofre, com prob. taxa_mutacao, uma
%    perturbacao gaussiana N(0, sigma). O resultado e truncado em [0, L]
%    para que a antena permaneca dentro da regiao.
%  - Ativacao: cada antena e ligada/desligada com prob. taxa_mut_ativa.
%    E isso que permite ao AG reduzir (ou aumentar) o numero de antenas.
m = rand(1, 2*M) < p.taxa_mutacao;
ind(m) = ind(m) + sigma * randn(1, nnz(m));
ind(1:2*M) = min(max(ind(1:2*M), 0), L);

ma = rand(1, M) < p.taxa_mut_ativa;
pos = 2*M + find(ma);
ind(pos) = 1 - ind(pos);
end
