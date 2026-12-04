function fig = plotar_solucao(ind, p, titulo)
% PLOTAR_SOLUCAO  Desenha a regiao, as antenas e suas areas de cobertura.
% A parte coberta da regiao (uniao, sem contagem dupla) aparece em verde.
if nargin < 3; titulo = 'Melhor solucao'; end
M = p.max_antenas;  L = p.lado;  r = p.raio;
[x, y] = decodificar(ind, M);

fig = figure('Color', 'w', 'Position', [100 100 640 600]);
hold on; box on;

% mapa de cobertura dentro da regiao
R = 300;  h = L / R;  c = (h/2):h:(L - h/2);
[X, Y] = meshgrid(c, c);
cob = false(size(X));
for j = 1:numel(x)
    cob = cob | ((X - x(j)).^2 + (Y - y(j)).^2 <= r^2);
end
img = ones(R, R, 3);
img(:,:,1) = 1 - 0.45 * cob;   img(:,:,2) = 1 - 0.10 * cob;   img(:,:,3) = 1 - 0.45 * cob;
image([c(1) c(end)], [c(1) c(end)], img);

% circulos de cobertura completos (inclusive a parte fora da regiao)
t = linspace(0, 2*pi, 200);
cores = lines(max(numel(x), 1));
for j = 1:numel(x)
    plot(x(j) + r*cos(t), y(j) + r*sin(t), '-', 'Color', cores(j,:), 'LineWidth', 1.5);
    plot(x(j), y(j), '^', 'MarkerSize', 10, 'MarkerFaceColor', cores(j,:), ...
        'MarkerEdgeColor', 'k');
    text(x(j) + 0.4, y(j) + 0.6, sprintf('A%d (%.2f; %.2f)', j, x(j), y(j)), ...
        'FontSize', 9, 'FontWeight', 'bold');
end

% contorno da regiao
plot([0 L L 0 0], [0 0 L L 0], 'k-', 'LineWidth', 2.5);

axis equal;
xlim([min([0, x - r]) - 1, max([L, x + r]) + 1]);
ylim([min([0, y - r]) - 1, max([L, y + r]) + 1]);
set(gca, 'YDir', 'normal');
xlabel('x [km]'); ylabel('y [km]');
grade = criar_grade(L, p.resolucao_final);
[C, n] = calcular_cobertura(ind, p, grade);
title({titulo, sprintf('%d antena(s) | cobertura %.3f km^2 (%.2f%%) | F = %.4f', ...
    n, C*L^2, 100*C, C - p.peso_antena*n)});
hold off;
end
