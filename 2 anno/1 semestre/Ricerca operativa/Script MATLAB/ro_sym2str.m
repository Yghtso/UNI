function s = ro_sym2str(e)
%RO_SYM2STR  Espressione simbolica (scalare, vettore o matrice) -> stringa leggibile.
%   Scalare: '5/3'. Vettore: '(5/3, 2/3)'. Matrice: '[a b; c d]'.
%   Funziona sia con MATLAB (Symbolic Math Toolbox) sia con Octave (pkg symbolic).

if ~isa(e, 'sym')
    if isscalar(e)
        s = ro_num(e);
        return
    end
    e = ro_sym(e);
end
[r, c] = size(e);
if r * c == 1
    s = pulisci(char(e));
elseif r == 1 || c == 1
    parti = cell(1, numel(e));
    for k = 1:numel(e)
        parti{k} = pulisci(char(e(k)));
    end
    s = ['(', strjoin(parti, ', '), ')'];
else
    righe = cell(1, r);
    for i = 1:r
        parti = cell(1, c);
        for j = 1:c
            parti{j} = pulisci(char(e(i, j)));
        end
        righe{i} = strjoin(parti, ' ');
    end
    s = ['[', strjoin(righe, '; '), ']'];
end
end

function s = pulisci(s)
s = strrep(s, '**', '^');
s = strrep(s, 'sqrt', 'sqrt');
s = regexprep(s, '\s+', ' ');
s = strtrim(s);
end
