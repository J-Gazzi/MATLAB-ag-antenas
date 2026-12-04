function fig = plotar_evolucao(res, p, titulo)
% PLOTAR_EVOLUCAO  Fitness e area coberta por geracao (melhor e media).
if nargin < 3; titulo = 'Evolucao do AG'; end
g = 0:(numel(res.hist_fit_melhor) - 1);
fig = figure('Color', 'w', 'Position', [100 100 800 600]);

subplot(3,1,1);
plot(g, res.hist_fit_melhor, 'b-', 'LineWidth', 2); hold on;
plot(g, res.hist_fit_media, 'r--', 'LineWidth', 1.2); hold off; grid on;
xlim([0 g(end)]); ylabel('Fitness'); legend('Melhor', 'Media da populacao', 'Location', 'southeast');
title(titulo);

subplot(3,1,2);
plot(g, res.hist_area_melhor, 'b-', 'LineWidth', 2); hold on;
plot(g, res.hist_area_media, 'r--', 'LineWidth', 1.2);
plot([g(1) g(end)], [p.lado^2 p.lado^2], 'k:', 'LineWidth', 1); hold off; grid on;
xlim([0 g(end)]); ylabel('Area coberta [km^2]'); legend('Melhor individuo', 'Media da populacao', ...
    'Area total', 'Location', 'southeast');

subplot(3,1,3);
stairs(g, res.hist_n_melhor, 'm-', 'LineWidth', 2); grid on;
ylim([0 p.max_antenas + 0.5]); xlim([0 g(end)]);
ylabel('N. antenas (melhor)'); xlabel('Geracao');
end
