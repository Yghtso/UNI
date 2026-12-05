function ro_tab(intest, righe)
%RO_TAB  Stampa una tabella di testo con colonne allineate.
%   ro_tab(intest, righe)
%   intest : cell array 1 x k con le intestazioni ({} = nessuna intestazione)
%   righe  : cell array r x k di stringhe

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
fprintf('%s\n', sep);
for i = 1:r
    riga = '|';
    for j = 1:k
        cella = tutto{i, j};
        riga = [riga, ' ', cella, repmat(' ', 1, larg(j) - length(cella)), ' |']; %#ok<AGROW>
    end
    fprintf('%s\n', riga);
    if i == 1 && ~isempty(intest)
        fprintf('%s\n', sep);
    end
end
fprintf('%s\n', sep);
end
