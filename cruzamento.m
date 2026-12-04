function [f1, f2] = cruzamento(a, b, M, L, p)
% CRUZAMENTO  Gera dois filhos a partir dos pais a e b.
%  'uniforme': para cada uma das M "vagas" de antena sorteia de qual pai
%              vem a antena inteira (x, y e ativo). Preserva antenas bem
%              posicionadas como blocos construtivos.
%  'blx'     : BLX-alfa nas coordenadas (filho em torno do intervalo entre
%              os pais) e troca uniforme do bit de ativacao.
switch lower(p.tipo_cruzamento)
    case 'blx'
        alfa = p.alfa_blx;
        ca = a(1:2*M);  cb = b(1:2*M);
        beta1 = -alfa + (1 + 2*alfa) * rand(1, 2*M);
        beta2 = -alfa + (1 + 2*alfa) * rand(1, 2*M);
        x1 = min(max(ca + beta1 .* (cb - ca), 0), L);
        x2 = min(max(cb + beta2 .* (ca - cb), 0), L);
        m = rand(1, M) < 0.5;
        a1 = a(2*M+1:end);  a2 = b(2*M+1:end);
        t = a1(m);  a1(m) = a2(m);  a2(m) = t;
        f1 = [x1, a1];  f2 = [x2, a2];
    otherwise % 'uniforme'
        m = rand(1, M) < 0.5;
        mask = [m, m, m];
        f1 = a;  f2 = b;
        f1(mask) = b(mask);
        f2(mask) = a(mask);
end
end
