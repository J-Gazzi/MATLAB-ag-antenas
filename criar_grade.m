function grade = criar_grade(L, R)
% CRIAR_GRADE  Pontos centrais de uma grade R x R sobre o quadrado [0,L]^2.
% Cada ponto representa uma celula de area (L/R)^2.
h = L / R;
c = (h/2):h:(L - h/2);
[X, Y] = meshgrid(c, c);
grade.x = X(:);
grade.y = Y(:);
grade.L = L;
end
