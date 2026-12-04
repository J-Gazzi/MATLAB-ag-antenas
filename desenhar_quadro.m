function desenhar_quadro(ind, p, g, F, C, hist_F, hist_A)
% DESENHAR_QUADRO  Atualiza a figura de animacao: melhor individuo da
% geracao atual (esquerda) e curvas de fitness/area ate agora (direita).
persistent fig
if isempty(fig) || ~ishandle(fig)
    fig = figure('Color', 'w', 'Position', [80 80 1100 520], 'Name', 'AG - Antenas');
end
set(0, 'CurrentFigure', fig); clf(fig);
M = p.max_antenas;  L = p.lado;  r = p.raio;
[x, y] = decodificar(ind, M);
t = linspace(0, 2*pi, 120);

subplot(1,2,1); hold on; box on;
fill([0 L L 0], [0 0 L L], [0.93 0.93 0.93], 'EdgeColor', 'none');
cores = lines(max(numel(x), 1));
for j = 1:numel(x)
    fill(x(j) + r*cos(t), y(j) + r*sin(t), cores(j,:), 'FaceAlpha', 0.25, ...
        'EdgeColor', cores(j,:), 'LineWidth', 1.5);
    plot(x(j), y(j), '^', 'MarkerSize', 9, 'MarkerFaceColor', cores(j,:), 'MarkerEdgeColor', 'k');
end
plot([0 L L 0 0], [0 0 L L 0], 'k-', 'LineWidth', 2.5);
axis equal; xlim([-r, L + r]); ylim([-r, L + r]);
xlabel('x [km]'); ylabel('y [km]');
title(sprintf('Geracao %d | %d antena(s) | %.2f%% | F = %.4f', g, numel(x), 100*C, F));
hold off;

gg = 0:(numel(hist_F) - 1);
subplot(2,2,2); plot(gg, hist_F, 'b-', 'LineWidth', 2); grid on;
xlim([0 p.num_geracoes]); ylabel('Melhor fitness');
subplot(2,2,4); plot(gg, hist_A, 'g-', 'LineWidth', 2); grid on;
xlim([0 p.num_geracoes]); ylim([0 L^2 * 1.05]);
ylabel('Area coberta [km^2]'); xlabel('Geracao');
drawnow;
end
