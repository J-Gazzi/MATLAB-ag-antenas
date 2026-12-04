function s = avaliar_configuracao(p, NE, F_otimo)
% AVALIAR_CONFIGURACAO  Roda o AG NE vezes com os parametros p e resume.
%   F_otimo (opcional): fitness otimo conhecido, usado para a taxa de
%   sucesso (execucoes que chegaram a menos de 0.001 do otimo).
if nargin < 3; F_otimo = NaN; end
p.mostrar = false;
F = zeros(NE,1); n = zeros(NE,1); C = zeros(NE,1); gc = zeros(NE,1); t = zeros(NE,1);
for e = 1:NE
    p.semente = p.semente_base + e;
    r = ag_antenas(p);
    F(e) = r.fitness; n(e) = r.n_antenas; C(e) = r.cobertura;
    gc(e) = r.ger_conv; t(e) = r.tempo;
end
s.F_media = mean(F);  s.F_desvio = std(F);  s.F_min = min(F);  s.F_max = max(F);
s.cob_media = 100 * mean(C);  s.n_media = mean(n);
s.ger_conv = mean(gc);  s.tempo = mean(t);
if isnan(F_otimo)
    s.sucesso = NaN;
else
    s.sucesso = 100 * mean(F >= F_otimo - 1e-3);
end
end
