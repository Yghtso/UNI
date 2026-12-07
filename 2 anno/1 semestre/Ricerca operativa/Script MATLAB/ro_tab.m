function ro_tab(intest, righe, stile)
%RO_TAB  Stampa una tabella di testo con colonne allineate.
%   ro_tab(intest, righe)
%   intest : cell array 1 x k con le intestazioni ({} = nessuna intestazione)
%   righe  : cell array r x k di stringhe
%   stile  : (facoltativo) stile di ro_stile per evidenziare la tabella

if nargin < 3, stile = ''; end
if isempty(intest)
    tutto = righe;
else
    tutto = [intest; righe];
end
[r, k] = size(tutto);
larg = zeros(1, k);
for j = 1:k
    for i = 1:r
        larg(j) = max(larg(j), length(tutto{i, j}));
    end
end
sep = '+';
for j = 1:k
    sep = [sep, repmat('-', 1, larg(j) + 2), '+']; %#ok<AGROW>
end
out(sep, stile);
for i = 1:r
    riga = '|';
    for j = 1:k
        cella = tutto{i, j};
        riga = [riga, ' ', cella, repmat(' ', 1, larg(j) - length(cella)), ' |']; %#ok<AGROW>
    end
    out(riga, stile);
    if i == 1 && ~isempty(intest)
        out(sep, stile);
    end
end
out(sep, stile);
end

function out(t, stile)
if isempty(stile), fprintf('%s\n', t); else, ro_stile(stile, '%s\n', t); end
end
