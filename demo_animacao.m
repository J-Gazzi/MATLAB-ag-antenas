%% DEMO_ANIMACAO - mostra o AG evoluindo em tempo real (ideal para o video)
% Roda o cenario do enunciado (200 km^2) e, em seguida, o cenario de
% 800 km^2, onde a busca pelas 4 posicoes otimas fica mais visivel.
clear; clc; close all;

p = config_ag(200);
p.animar = true;  p.passo_anim = 1;  p.num_geracoes = 60;  p.semente = 7;
r1 = ag_antenas(p);
fprintf('200 km^2: %d antena(s), cobertura %.3f%%, F = %.5f\n', ...
    r1.n_antenas, 100*r1.cobertura, r1.fitness);
pause(2);

p = config_ag(800);
p.animar = true;  p.passo_anim = 2;  p.num_geracoes = 120;  p.semente = 7;
r2 = ag_antenas(p);
fprintf('800 km^2: %d antena(s), cobertura %.3f%%, F = %.5f\n', ...
    r2.n_antenas, 100*r2.cobertura, r2.fitness);
