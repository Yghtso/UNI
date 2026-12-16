function out = ro_risultati(azione, varargin)
%RO_RISULTATI  Raccoglie i risultati essenziali di un esercizio (tabelle del
%   compito e risposte) per stamparli in cima, prima dello svolgimento.
%   ro_risultati('reset')                     svuota e attiva la raccolta
%   ro_risultati('stop')                      svuota e la disattiva
%   ro_risultati('tab', intest, righe)        aggiunge una tabella
%   ro_risultati('riga', fmt, ...)            aggiunge una riga di testo
%   ro_risultati('avviso', fmt, ...)          aggiunge un avviso (in rosso)
%   ro_risultati('stampa' [, lista])          stampa quanto raccolto (o la lista data)
%   lista = ro_risultati('prendi')            restituisce quanto raccolto
%   ro_risultati('off') / ('on')              sospende / riattiva la raccolta

persistent L attivo incompito
if isempty(incompito), incompito = false; end
if isempty(attivo), attivo = false; end   % raccoglie solo dentro ro_compito
if isempty(L), L = {}; end
out = [];
switch azione
    case 'reset', L = {}; attivo = true;
    case 'stop', L = {}; attivo = false;
    case 'compito'
        % ro_risultati('compito', true/false): dentro ro_compito (i dati li stampa lui)
        % ro_risultati('compito'): true se siamo dentro ro_compito
        if isempty(varargin), out = incompito; else, incompito = logical(varargin{1}); end
    case 'off', attivo = false;
    case 'on', attivo = true;
    case 'tab'
        if attivo, L(end+1, :) = {'tab', varargin}; end
    case 'registra'
        out = attivo && incompito;
    case 'voce'
        if attivo, L(end+1, :) = {'voce', sprintf(varargin{:})}; end
    case 'riga'
        if attivo, L(end+1, :) = {'riga', sprintf(varargin{:})}; end
    case 'avviso'
        if attivo, L(end+1, :) = {'avviso', sprintf(varargin{:})}; end
    case 'vuoto'
        out = isempty(L);
    case 'prendi'
        out = L;
    case 'stampa'
        a0 = attivo; attivo = false;   % gli avvisi ristampati non si registrano di nuovo
        if ~isempty(varargin), LL = varargin{1}; else, LL = L; end
        if isempty(LL), fprintf('(nessuna tabella)\n'); end
        for k = 1:size(LL, 1)
            switch LL{k, 1}
                case 'tab'
                    a = LL{k, 2};
                    ro_tab(a{1}, a{2}, 'risultato');
                case 'voce'
                    ro_stile('voce', '%s', LL{k, 2});
                case 'riga'
                    ro_stile('risultato', '%s\n', LL{k, 2});
                case 'avviso'
                    ro_stile('avviso', '%s\n', LL{k, 2});
            end
        end
        attivo = a0;
end
end
