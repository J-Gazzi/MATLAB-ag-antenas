%% ESTUDO_PARAMETROS - efeito dos parametros do AG
% Varia um parametro por vez a partir da configuracao base e roda cada
% configuracao 10 vezes (mesmas sementes para todas, comparacao justa).
%
% O cenario do enunciado (200 km^2) e resolvido em poucas geracoes, o que
% esconde diferencas entre parametros. Por isso o estudo usa tambem um
% cenario mais dificil, com o MESMO AG: regiao de 800 km^2 (lado 28,28 km),
% onde 4 antenas bastam para cobrir 100% (ex.: uma no centro de cada
% quadrante), logo o otimo e F* = 1 - 4*0.02 = 0.92.
clear; clc; close all;
NE = 10;
area_estudo = 800;  F_otimo = 0.92;
G_estudo = 100;     % orcamento menor de geracoes para evidenciar diferencas

base = config_ag(area_estudo);
base.num_geracoes = G_estudo;
if ~exist(base.pasta_saida, 'dir'); mkdir(base.pasta_saida); end

% {rotulo, campo, valor}
testes = {
    'Base',               '',                 [];
    'Pop = 20',           'tam_pop',          20;
    'Pop = 120',          'tam_pop',          120;
    'Pc = 0',             'taxa_cruzamento',  0;
    'Pc = 0.5',           'taxa_cruzamento',  0.5;
    'Pm = 0.02',          'taxa_mutacao',     0.02;
    'Pm = 0.30',          'taxa_mutacao',     0.30;
    'Elite = 0',          'num_elite',        0;
    'Elite = 6',          'num_elite',        6;
    'Torneio = 2',        'tam_torneio',      2;
    'Torneio = 6',        'tam_torneio',      6;
    'Cruz. BLX',          'tipo_cruzamento',  'blx';
    'Sigma fixo 0.15',    'sigma_fim',        0.15;
};

nt = size(testes, 1);
S = cell(nt, 1);
fprintf('Estudo de parametros - regiao %d km^2, %d geracoes, %d execucoes/config\n\n', ...
    area_estudo, G_estudo, NE);
fprintf('%-18s %-9s %-8s %-9s %-8s %-8s %-8s %-7s\n', 'Config', 'F media', ...
    'desvio', 'Cob[%]', 'Antenas', 'Suc[%]', 'GerConv', 't[s]');
for k = 1:nt
    p = base;
    if ~isempty(testes{k,2}); p.(testes{k,2}) = testes{k,3}; end
    S{k} = avaliar_configuracao(p, NE, F_otimo);
    fprintf('%-18s %-9.5f %-8.5f %-9.3f %-8.2f %-8.0f %-8.1f %-7.2f\n', testes{k,1}, ...
        S{k}.F_media, S{k}.F_desvio, S{k}.cob_media, S{k}.n_media, S{k}.sucesso, ...
        S{k}.ger_conv, S{k}.tempo);
end

fid = fopen(fullfile(base.pasta_saida, 'estudo_parametros.csv'), 'w');
fprintf(fid, 'config;F_media;F_desvio;F_min;F_max;cobertura_pct;antenas;sucesso_pct;ger_conv;tempo_s\n');
for k = 1:nt
    s = S{k};
    fprintf(fid, '%s;%.5f;%.5f;%.5f;%.5f;%.3f;%.2f;%.0f;%.1f;%.2f\n', testes{k,1}, ...
        s.F_media, s.F_desvio, s.F_min, s.F_max, s.cob_media, s.n_media, s.sucesso, ...
        s.ger_conv, s.tempo);
end
fclose(fid);

Fm = cellfun(@(s) s.F_media, S);  Fd = cellfun(@(s) s.F_desvio, S);
Gc = cellfun(@(s) s.ger_conv, S);
fig = figure('Color', 'w', 'Position', [100 100 1300 650]);
subplot(2,1,1);
bar(Fm); hold on; errorbar(1:nt, Fm, Fd, 'k.');
plot([0.5 nt+0.5], [F_otimo F_otimo], 'r--'); hold off; grid on;
ylim([min(Fm - Fd) - 0.02, F_otimo + 0.01]);
set(gca, 'XTick', 1:nt, 'XTickLabel', testes(:,1));
set(gca, 'FontSize', 8); try; set(gca, 'XTickLabelRotation', 25); catch; end
ylabel('Fitness final (media \pm desvio)');
title(sprintf('Efeito dos parametros (regiao %d km^2, %d geracoes, %d execucoes)', ...
    area_estudo, G_estudo, NE));
subplot(2,1,2);
bar(Gc); grid on;
set(gca, 'XTick', 1:nt, 'XTickLabel', testes(:,1));
set(gca, 'FontSize', 8); try; set(gca, 'XTickLabelRotation', 25); catch; end
ylabel('Geracao de convergencia (media)');
print(fig, fullfile(base.pasta_saida, 'estudo_parametros.png'), '-dpng', '-r150');

%% Peso da penalidade por antena (w) -> compromisso cobertura x n. antenas
pesos = [0.005 0.02 0.05 0.10 0.20];
fprintf('\nEfeito do peso w (regiao %d km^2, %d geracoes)\n', area_estudo, base.num_geracoes);
fprintf('%-7s %-9s %-9s %-8s\n', 'w', 'F media', 'Cob[%]', 'Antenas');
Wc = zeros(size(pesos)); Wn = Wc;
pw = base;  pw.num_geracoes = 150;
for k = 1:numel(pesos)
    pw.peso_antena = pesos(k);
    s = avaliar_configuracao(pw, NE);
    Wc(k) = s.cob_media;  Wn(k) = s.n_media;
    fprintf('%-7.3f %-9.5f %-9.3f %-8.2f\n', pesos(k), s.F_media, s.cob_media, s.n_media);
end
fid = fopen(fullfile(base.pasta_saida, 'estudo_peso.csv'), 'w');
fprintf(fid, 'peso_w;cobertura_pct;antenas\n');
for k = 1:numel(pesos); fprintf(fid, '%.3f;%.3f;%.2f\n', pesos(k), Wc(k), Wn(k)); end
fclose(fid);

fig2 = figure('Color', 'w', 'Position', [100 100 800 400]);
subplot(1,2,1); plot(pesos, Wc, 'o-', 'LineWidth', 2); grid on;
xlabel('Peso w'); ylabel('Cobertura media [%]');
subplot(1,2,2); plot(pesos, Wn, 's-', 'LineWidth', 2); grid on;
xlabel('Peso w'); ylabel('Antenas (media)'); ylim([0 5.5]);
print(fig2, fullfile(base.pasta_saida, 'estudo_peso.png'), '-dpng', '-r150');
fprintf('\nResultados salvos em ./%s\n', base.pasta_saida);
