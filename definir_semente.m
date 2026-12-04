function definir_semente(s)
% DEFINIR_SEMENTE  Fixa a semente aleatoria (reprodutibilidade).
% Funciona em MATLAB e em GNU Octave.
try
    rng(s);
catch
    rand('seed', s); randn('seed', s); %#ok<RAND>
end
end
