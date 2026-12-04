function [x, y] = decodificar(ind, M)
% DECODIFICAR  Devolve as coordenadas das antenas ativas do cromossomo.
a = ind(2*M+1:3*M) > 0.5;
x = ind(1:M);      x = x(a);
y = ind(M+1:2*M);  y = y(a);
end
