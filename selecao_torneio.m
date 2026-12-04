function idx = selecao_torneio(fit, k)
% SELECAO_TORNEIO  Sorteia k individuos e devolve o indice do melhor.
% A pressao seletiva cresce com k (k = 2 ou 3 costuma equilibrar
% exploracao e convergencia).
cand = randi(numel(fit), 1, k);
[~, j] = max(fit(cand));
idx = cand(j);
end
