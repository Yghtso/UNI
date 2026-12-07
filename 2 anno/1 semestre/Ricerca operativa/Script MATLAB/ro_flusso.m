function ro_flusso(titolo, archi, x, u, stato, piede, bigM)
%RO_FLUSSO  Riquadro evidenziato con il flusso arco per arco.
%   ro_flusso(titolo, archi, x, u, stato, piede, bigM)
%   archi : m x 2,  x : flusso,  u : capacita' ([] = non stampare)
%   stato : 0 = L, 1 = T, 2 = U, oppure cell array di etichette ([] = non stampare)
%   piede : cell array di righe da stampare sotto la tabella (costo, valore, ...)
%   bigM  : valore usato per la capacita' M (stampato come "M")

if nargin < 7, bigM = []; end
m = size(archi, 1);
intest = [{'Arco'}, arrayfun(@(k) sprintf('(%d,%d)', archi(k, 1), archi(k, 2)), 1:m, 'UniformOutput', false)];
righe = [{'x'}, arrayfun(@(k) num(x(k), bigM), 1:m, 'UniformOutput', false)];
if ~isempty(u)
    righe(end+1, :) = [{'u'}, arrayfun(@(k) num(u(k), bigM), 1:m, 'UniformOutput', false)];
end
if iscell(stato)
    righe(end+1, :) = [{'stato'}, stato(:)'];
elseif ~isempty(stato)
    nomi = {'L', 'T', 'U'};
    righe(end+1, :) = [{'insieme'}, arrayfun(@(k) nomi{stato(k) + 1}, 1:m, 'UniformOutput', false)];
end
ro_stile('risultato', '\n>>>>> %s <<<<<\n', upper(titolo));
ro_tab(intest, righe, 'risultato');
for i = 1:numel(piede)
    ro_stile('risultato', '%s\n', piede{i});
end
if strncmpi(titolo, 'SOLUZIONE', 9)
    ro_risultati('riga', '%s', regexprep(titolo, '^SOLUZIONE:\s*', ''));
    ro_risultati('tab', intest, righe);
    for i = 1:numel(piede), ro_risultati('riga', '%s', piede{i}); end
end
end

function s = num(v, bigM)
if isempty(bigM), s = ro_num(v); else, s = ro_num(v, bigM); end
end
