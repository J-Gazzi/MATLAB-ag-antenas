function pop = inicializar_populacao(N, M, L, prob_ativa)
% INICIALIZAR_POPULACAO  Populacao aleatoria: posicoes uniformes dentro da
% regiao e cada antena ativa com probabilidade prob_ativa.
pop = [L * rand(N, M), L * rand(N, M), double(rand(N, M) < prob_ativa)];
for i = 1:N
    pop(i,:) = reparar(pop(i,:), M);
end
end
