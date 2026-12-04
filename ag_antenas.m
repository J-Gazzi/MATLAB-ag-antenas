function res = ag_antenas(p)
% AG_ANTENAS  Executa uma rodada do Algoritmo Genetico.
%
% Representacao (cromossomo = vetor-linha com 3*M genes, M = max_antenas):
%     [x1 ... xM | y1 ... yM | a1 ... aM]
%   x,y : coordenadas (km) do centro de cada antena, reais em [0, lado]
%   a   : 1 se a antena esta instalada (ativa), 0 caso contrario
% Assim um individuo representa uma configuracao com 1 a M antenas.
%
% Saida (struct res):
%   melhor      cromossomo do melhor individuo encontrado
%   fitness, cobertura (fracao), area (km^2), n_antenas
%   hist_*      evolucao por geracao (melhor e media da populacao)
%   ger_conv    geracao em que o melhor fitness chegou a 0.001 do final
%   tempo       tempo de execucao [s]

if isfield(p, 'semente'); definir_semente(p.semente); end
t0 = tic;

M = p.max_antenas;  N = p.tam_pop;  G = p.num_geracoes;  L = p.lado;
E = min(p.num_elite, N);
grade = criar_grade(L, p.resolucao);

pop = inicializar_populacao(N, M, L, p.prob_ativa_ini);
[fit, cob, nant] = avaliar_populacao(pop, p, grade);

hist_fit_melhor = zeros(G+1,1);  hist_fit_media = zeros(G+1,1);
hist_area_melhor = zeros(G+1,1); hist_area_media = zeros(G+1,1);
hist_n_melhor = zeros(G+1,1);
[hist_fit_melhor(1), hist_fit_media(1), hist_area_melhor(1), ...
    hist_area_media(1), hist_n_melhor(1)] = registrar(fit, cob, nant, L);

for g = 1:G
    % desvio da mutacao decresce linearmente: exploracao -> refinamento
    frac  = (g-1) / max(G-1, 1);
    sigma = (p.sigma_ini + (p.sigma_fim - p.sigma_ini) * frac) * L;

    [~, ordem] = sort(fit, 'descend');
    nova = zeros(size(pop));
    nova(1:E,:) = pop(ordem(1:E),:);          % ELITISMO

    k = E + 1;
    while k <= N
        i1 = selecao_torneio(fit, p.tam_torneio);   % SELECAO
        i2 = selecao_torneio(fit, p.tam_torneio);
        if rand < p.taxa_cruzamento                 % CRUZAMENTO
            [f1, f2] = cruzamento(pop(i1,:), pop(i2,:), M, L, p);
        else
            f1 = pop(i1,:);  f2 = pop(i2,:);
        end
        f1 = reparar(mutacao(f1, M, L, sigma, p), M);   % MUTACAO + reparo
        f2 = reparar(mutacao(f2, M, L, sigma, p), M);
        nova(k,:) = f1;
        if k + 1 <= N; nova(k+1,:) = f2; end
        k = k + 2;
    end

    pop = nova;
    [fit, cob, nant] = avaliar_populacao(pop, p, grade);
    [hist_fit_melhor(g+1), hist_fit_media(g+1), hist_area_melhor(g+1), ...
        hist_area_media(g+1), hist_n_melhor(g+1)] = registrar(fit, cob, nant, L);

    if isfield(p, 'animar') && p.animar && (mod(g, p.passo_anim) == 0 || g == 1 || g == G)
        [~, ib] = max(fit);
        desenhar_quadro(pop(ib,:), p, g, fit(ib), cob(ib), ...
            hist_fit_melhor(1:g+1), hist_area_melhor(1:g+1));
    end
    if p.mostrar && (mod(g, 25) == 0 || g == G)
        fprintf('   ger %4d | melhor F = %.5f | area = %7.3f km2 | antenas = %d\n', ...
            g, hist_fit_melhor(g+1), hist_area_melhor(g+1), hist_n_melhor(g+1));
    end
end

[~, ib] = max(fit);
res.melhor     = pop(ib,:);
res.fitness    = fit(ib);
res.cobertura  = cob(ib);
res.area       = cob(ib) * L^2;
res.n_antenas  = nant(ib);
res.hist_fit_melhor  = hist_fit_melhor;
res.hist_fit_media   = hist_fit_media;
res.hist_area_melhor = hist_area_melhor;
res.hist_area_media  = hist_area_media;
res.hist_n_melhor    = hist_n_melhor;
res.ger_conv = find(hist_fit_melhor >= hist_fit_melhor(end) - 1e-3, 1) - 1;
res.tempo = toc(t0);
end

function [fm, fmed, am, amed, nm] = registrar(fit, cob, nant, L)
[fm, i] = max(fit);
fmed = mean(fit);
am   = cob(i) * L^2;
amed = mean(cob) * L^2;
nm   = nant(i);
end
