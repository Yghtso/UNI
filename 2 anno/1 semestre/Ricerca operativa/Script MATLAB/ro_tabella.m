function ro_tabella(voce, intest, righe, piede)
%RO_TABELLA  Tabella "da compito": va nella sezione TABELLE di ro_compito.
%   ro_tabella(voce, intest, righe)          voce = nome della tabella
%   ro_tabella(voce, intest, righe, piede)   piede = righe di testo sotto
%   Dentro ro_compito la tabella viene solo registrata (niente doppioni nei
%   CALCOLI); usata da sola viene stampata subito.
if nargin < 4, piede = {}; end
if ro_risultati('registra')
    ro_risultati('voce', '%s', voce);
    ro_risultati('tab', intest, righe);
    for i = 1:numel(piede), ro_risultati('riga', '%s', piede{i}); end
else
    ro_stile('voce', '%s', voce);
    ro_tab(intest, righe, 'risultato');
    for i = 1:numel(piede), ro_stile('risultato', '%s\n', piede{i}); end
end
end
