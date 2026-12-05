function sols = ro_solve(eqs, incognite)
%RO_SOLVE  Risolve un sistema simbolico e restituisce una matrice simbolica
%   (una riga per soluzione, una colonna per incognita), scartando le
%   soluzioni non reali o che contengono parametri liberi.
%   Funziona sia con MATLAB (struct con campi colonna) sia con Octave
%   (cell array di struct).

nv = numel(incognite);
sols = sym(zeros(0, nv));
try
    if numel(eqs) == 1
        S = solve(eqs, incognite);
    else
        S = solve(eqs(:).', incognite);
    end
catch
    return
end
righe = {};
if iscell(S)
    for k = 1:numel(S)
        righe{end+1} = da_struct(S{k}, incognite); %#ok<AGROW>
    end
elseif isstruct(S)
    nomi = fieldnames(S);
    if isempty(nomi), return; end
    ns = numel(S(1).(nomi{1}));
    if numel(S) > 1
        for k = 1:numel(S)
            righe{end+1} = da_struct(S(k), incognite); %#ok<AGROW>
        end
    else
        for k = 1:ns
            r = sym(zeros(1, nv));
            for j = 1:nv
                nome = char(incognite(j));
                if ~isfield(S, nome), r = []; break; end
                r(j) = S.(nome)(k);
            end
            righe{end+1} = r; %#ok<AGROW>
        end
    end
else
    % una sola incognita: vettore di soluzioni
    S = S(:);
    for k = 1:numel(S)
        righe{end+1} = S(k); %#ok<AGROW>
    end
end
for k = 1:numel(righe)
    r = righe{k};
    if isempty(r), continue; end
    if ~isempty(symvar(r))
        continue      % soluzione con parametri liberi
    end
    v = double(r);
    if any(abs(imag(v)) > 1e-9), continue; end
    sols(end+1, :) = simplify(r); %#ok<AGROW>
end
end

function r = da_struct(s, incognite)
nv = numel(incognite);
r = sym(zeros(1, nv));
for j = 1:nv
    nome = char(incognite(j));
    if isfield(s, nome)
        r(j) = s.(nome);
    else
        r = [];   % incognita libera
        return
    end
end
end
