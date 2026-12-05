function P = ro_punti(testi)
%RO_PUNTI  Converte punti scritti come testo in righe simboliche esatte.
%   P = ro_punti({'(1, 0)', '(-2, 0)', '(-1/6, sqrt(143)/6)'})
%   Ogni punto e' una stringa "(a, b)" con numeri, frazioni e radici
%   (sqrt). Restituisce una matrice sym con una riga per punto.
%   Una cella vuota {} (o []) restituisce [] (= punti da trovare).

if isempty(testi), P = []; return; end
if isa(testi, 'sym'), P = testi; return; end          % gia' simbolici
if isnumeric(testi), P = ro_sym(testi); return; end  % numeri (interi o frazioni)
if ischar(testi), testi = {testi}; end
righe = cell(numel(testi), 1);
for k = 1:numel(testi)
    s = strtrim(testi{k});
    s = regexprep(s, '^[\(\[]\s*', '');
    s = regexprep(s, '\s*[\)\]]$', '');
    parti = dividi(s);
    r = sym(zeros(1, numel(parti)));
    for i = 1:numel(parti)
        r(i) = da_testo(strtrim(parti{i}));
    end
    righe{k} = r;
end
n = cellfun(@numel, righe);
if any(n ~= n(1))
    error('ro_punti: i punti non hanno tutti lo stesso numero di coordinate.');
end
P = vertcat(righe{:});
end

function parti = dividi(s)
% divide sulle virgole "esterne" (non dentro le parentesi di sqrt(...))
parti = {}; liv = 0; ini = 1;
for i = 1:numel(s)
    switch s(i)
        case '(', liv = liv + 1;
        case ')', liv = liv - 1;
        case ','
            if liv == 0, parti{end+1} = s(ini:i-1); ini = i + 1; end %#ok<AGROW>
    end
end
parti{end+1} = s(ini:end);
end

function v = da_testo(t)
if isempty(regexp(t, '^[0-9\s\.\+\-\*/\^\(\)sqrt]+$', 'once'))
    error('ro_punti: coordinata non valida "%s" (usa numeri, frazioni e sqrt).', t);
end
if exist('str2sym', 'file') || exist('str2sym', 'builtin')
    v = str2sym(t);            % MATLAB
else
    v = sym(t);                % Octave (pacchetto symbolic)
end
v = simplify(v);
end
