%% MAIN - Algoritmo Genetico para Posicionamento de Antenas
% Executa o AG num_execucoes vezes (padrao: 10), faz a analise estatistica,
% escolhe a melhor solucao e gera graficos e arquivos em ./resultados.
clear; clc; close all;

p = config_ag();
if ~exist(p.pasta_saida, 'dir'); mkdir(p.pasta_saida); end
NE = p.num_execucoes;

fprintf('=====================================================\n');
fprintf(' AG - Posicionamento de Antenas\n');
fprintf(' Regiao: %.0f km^2 (lado %.4f km) | raio %.0f km | max %d antenas\n', ...
    p.area_regiao, p.lado, p.raio, p.max_antenas);
fprintf(' Pop %d | Ger %d | Pc %.2f (%s) | Pm %.2f | Pm_ativ %.2f | Elite %d | Torneio %d\n', ...
    p.tam_pop, p.num_geracoes, p.taxa_cruzamento, p.tipo_cruzamento, ...
    p.taxa_mutacao, p.taxa_mut_ativa, p.num_elite, p.tam_torneio);
fprintf(' Fitness: F = C - %.3f * n\n', p.peso_antena);
fprintf('=====================================================\n');

res = cell(NE, 1);
for e = 1:NE
    p.semente = p.semente_base + e;
    fprintf('\nExecucao %d/%d (semente %d)\n', e, NE, p.semente);
    res{e} = ag_antenas(p);
end

%% Reavaliacao em alta resolucao e tabela de resultados
grade_f = criar_grade(p.lado, p.resolucao_final);
F = zeros(NE,1); A = zeros(NE,1); C = zeros(NE,1); n = zeros(NE,1);
gc = zeros(NE,1); tt = zeros(NE,1);
for e = 1:NE
    [C(e), n(e)] = calcular_cobertura(res{e}.melhor, p, grade_f);
    A(e) = C(e) * p.lado^2;
    F(e) = C(e) - p.peso_antena * n(e);
    gc(e) = res{e}.ger_conv;  tt(e) = res{e}.tempo;
end

fprintf('\n%-5s %-8s %-12s %-10s %-9s %-9s %-8s\n', 'Exec', 'Antenas', ...
    'Area[km2]', 'Cob[%]', 'Fitness', 'GerConv', 'Tempo[s]');
for e = 1:NE
    fprintf('%-5d %-8d %-12.4f %-10.3f %-9.5f %-9d %-8.2f\n', ...
        e, n(e), A(e), 100*C(e), F(e), gc(e), tt(e));
end
est = @(v) [mean(v) std(v) min(v) max(v)];
fprintf('\nEstatisticas (media | desvio | min | max)\n');
fprintf(' Fitness  : %.5f | %.5f | %.5f | %.5f\n', est(F));
fprintf(' Area     : %.4f | %.4f | %.4f | %.4f km2\n', est(A));
fprintf(' Cobertura: %.3f | %.3f | %.3f | %.3f %%\n', est(100*C));
fprintf(' Antenas  : %.2f | %.2f | %d | %d\n', est(n));
fprintf(' Ger. conv: %.1f | %.1f | %d | %d\n', est(gc));

%% Melhor solucao (maior fitness; empate -> menos antenas)
chave = [F, -n];
[~, ord] = sortrows(chave, [-1 -2]);
b = ord(1);
best = res{b}.melhor;
[xb, yb] = decodificar(best, p.max_antenas);
[Cb, nb, Aind] = calcular_cobertura(best, p, grade_f);
sobreposicao = sum(Aind) - Cb * p.lado^2;

fprintf('\n================ MELHOR SOLUCAO (execucao %d) ================\n', b);
for j = 1:nb
    fprintf(' Antena %d: (x, y) = (%.4f, %.4f) km\n', j, xb(j), yb(j));
end
fprintf(' Antenas utilizadas : %d\n', nb);
fprintf(' Area coberta       : %.4f km2 de %.0f km2\n', Cb * p.lado^2, p.area_regiao);
fprintf(' Percentual coberto : %.3f %%\n', 100 * Cb);
fprintf(' Area sobreposta    : %.4f km2\n', sobreposicao);
fprintf(' Fitness            : %.5f\n', Cb - p.peso_antena * nb);
fprintf('==============================================================\n');

%% Arquivos
fid = fopen(fullfile(p.pasta_saida, 'execucoes.csv'), 'w');
fprintf(fid, 'execucao;semente;antenas;area_km2;cobertura_pct;fitness;ger_conv;tempo_s\n');
for e = 1:NE
    fprintf(fid, '%d;%d;%d;%.4f;%.3f;%.5f;%d;%.2f\n', e, p.semente_base + e, ...
        n(e), A(e), 100*C(e), F(e), gc(e), tt(e));
end
fclose(fid);

fid = fopen(fullfile(p.pasta_saida, 'melhor_solucao.txt'), 'w');
fprintf(fid, 'Melhor solucao - execucao %d\n', b);
for j = 1:nb
    fprintf(fid, 'Antena %d: x = %.4f km, y = %.4f km\n', j, xb(j), yb(j));
end
fprintf(fid, 'Antenas: %d\nArea coberta: %.4f km2\nCobertura: %.3f %%\nSobreposicao: %.4f km2\nFitness: %.5f\n', ...
    nb, Cb * p.lado^2, 100*Cb, sobreposicao, Cb - p.peso_antena*nb);
fclose(fid);
save(fullfile(p.pasta_saida, 'resultados.mat'), 'res', 'p', 'F', 'A', 'C', 'n', 'gc', 'tt', 'b');

%% Graficos
f1 = plotar_solucao(best, p, sprintf('Melhor solucao (execucao %d)', b));
print(f1, fullfile(p.pasta_saida, 'melhor_solucao.png'), '-dpng', '-r150');

f2 = plotar_evolucao(res{b}, p, sprintf('Evolucao - execucao %d', b));
print(f2, fullfile(p.pasta_saida, 'evolucao_melhor.png'), '-dpng', '-r150');

f3 = figure('Color', 'w', 'Position', [100 100 900 650]);
subplot(2,2,[1 2]); hold on;
for e = 1:NE
    plot(0:p.num_geracoes, res{e}.hist_fit_melhor, 'LineWidth', 1.2);
end
hold off; grid on; xlim([0 p.num_geracoes]); xlabel('Geracao'); ylabel('Melhor fitness');
title(sprintf('Convergencia das %d execucoes', NE));
subplot(2,2,3);
bar(F); hold on; plot([0.5 NE+0.5], [mean(F) mean(F)], 'r--', 'LineWidth', 1.5); hold off;
ylim([min(F) - 0.01, max(F) + 0.005]); xlim([0.5 NE+0.5]); grid on;
xlabel('Execucao'); ylabel('Fitness final'); title('Fitness final (-- media)');
subplot(2,2,4);
bar(n); grid on; ylim([0 p.max_antenas + 0.5]); xlim([0.5 NE+0.5]);
xlabel('Execucao'); ylabel('Antenas'); title('Antenas na solucao final');
print(f3, fullfile(p.pasta_saida, 'execucoes.png'), '-dpng', '-r150');

fprintf('\nArquivos salvos em ./%s\n', p.pasta_saida);
