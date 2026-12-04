function ind = reparar(ind, M)
% REPARAR  Garante que o individuo tenha pelo menos uma antena ativa
% (configuracao sem antenas nao e uma solucao valida).
if ~any(ind(2*M+1:3*M) > 0.5)
    ind(2*M + randi(M)) = 1;
end
end
