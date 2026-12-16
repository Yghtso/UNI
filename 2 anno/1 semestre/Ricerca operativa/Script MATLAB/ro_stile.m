function ro_stile(tipo, fmt, varargin)
%RO_STILE  Stampa evidenziata nella Command Window.
%   ro_stile('esercizio', testo)   banner grande di inizio esercizio
%   ro_stile('sezione', testo)     DATI / TABELLE / CALCOLI (====)
%   ro_stile('titolo', fmt, ...)   titolo di un algoritmo (----)
%   ro_stile('passo', fmt, ...)    inizio di un passo (>>)
%   ro_stile('voce', fmt, ...)     nome di una tabella o di un blocco ([...])
%   ro_stile('fine', testo)        non stampa niente (compatibilita')
%   ro_stile('risultato', fmt, ...) risultato o risposta (in grassetto / verde)
%   ro_stile('avviso', fmt, ...)   attenzione (in rosso)
%   ro_stile('colori', true/false) accende/spegne gli stili (default acceso)
%
%   In MATLAB (finestra normale) si usano il grassetto (<strong>) e il rosso
%   (fprintf su stderr); nel terminale (Octave o matlab -nodesktop) i colori
%   ANSI. Con i colori spenti si stampa testo semplice (utile con diary).

persistent acceso cattura
if isempty(acceso), acceso = true; end
if isempty(cattura), cattura = false; end
if strcmp(tipo, 'colori'), acceso = logical(fmt); return; end
% ro_stile('cattura', true/false): l'output viene catturato con evalc e
% ristampato da ro_compito; in MATLAB il rosso (stderr) viene allora marcato
% con ro_stile('marca') e ristampato su stderr da ro_stile('ristampa', testo)
if strcmp(tipo, 'cattura'), cattura = logical(fmt); return; end
if strcmp(tipo, 'ristampa'), ristampa(fmt); return; end
if nargin < 2, fmt = ''; end
testo = sprintf(fmt, varargin{:});
if strcmp(tipo, 'avviso'), ro_risultati('avviso', '%s', strtrim(testo)); end
% eventuali a capo iniziali/finali restano fuori dallo stile
lead = regexp(testo, '^\n*', 'match', 'once');
tail = regexp(testo, '\n*$', 'match', 'once');
corpo = testo(numel(lead)+1:end-numel(tail));
if isempty(tail), tail = sprintf('\n'); end

desk = ~exist('OCTAVE_VERSION', 'builtin') && usejava('desktop');
if ~acceso
    modo = 'semplice';
elseif desk
    modo = 'matlab';
else
    modo = 'ansi';
end

% intestazioni standard: il chiamante passa solo il testo, la cornice e' fissa
%   esercizio  ######## (banner)        sezione  ==== DATI / TABELLE / CALCOLI ====
%   titolo     ---- algoritmo ----      passo    >> passo
%   voce       [nome di una tabella o di un blocco di calcoli]
if any(strcmp(tipo, {'sezione', 'titolo', 'passo', 'voce'}))
    corpo = regexprep(corpo, '^[=\-<> ]+', '');
    corpo = regexprep(corpo, '[=\-<> :]+$', '');
end
switch tipo
    case 'esercizio'
        riga = repmat('#', 1, 78);
        corpo = sprintf('%s\n##  %s\n%s', riga, upper(corpo), riga);
        lead = sprintf('\n\n');
        stile = 'banner';
    case 'fine'
        return          % niente marcatore di fine esercizio
    case 'sezione'
        corpo = sprintf('==== %s %s', upper(corpo), repmat('=', 1, max(3, 72 - numel(corpo))));
        lead = sprintf('\n');
        stile = 'sezione';
    case 'titolo'
        corpo = sprintf('---- %s %s', corpo, repmat('-', 1, max(3, 72 - numel(corpo))));
        lead = sprintf('\n');
        stile = 'titolo';
    case 'passo'
        corpo = ['>> ', corpo];
        lead = sprintf('\n');
        stile = 'passo';
    case 'voce'
        corpo = ['[', corpo, ']'];
        stile = 'voce';
    otherwise
        stile = tipo;
end

switch modo
    case 'semplice'
        fprintf('%s%s%s', lead, corpo, tail);
    case 'matlab'
        switch stile
            case 'avviso'
                if cattura      % evalc: marco le righe, il rosso lo mette 'ristampa'
                    righe = strsplit(corpo, sprintf('\n'));
                    righe = cellfun(@(r) [marca() r], righe, 'UniformOutput', false);
                    fprintf('%s%s%s', lead, strjoin(righe, sprintf('\n')), tail);
                else
                    fprintf(2, '%s%s%s', lead, corpo, tail);   % rosso
                end
            otherwise
                righe = strsplit(corpo, sprintf('\n'));
                righe = cellfun(@(r) ['<strong>' r '</strong>'], righe, 'UniformOutput', false);
                fprintf('%s%s%s', lead, strjoin(righe, sprintf('\n')), tail);
        end
    case 'ansi'
        switch stile
            case 'banner',    c = '1;97;44';   % bianco grassetto su blu
            case 'sezione',   c = '1;35';      % magenta grassetto
            case 'voce',      c = '36';        % ciano
            case 'fine',      c = '2;36';      % ciano tenue
            case 'titolo',    c = '1;36';      % ciano grassetto
            case 'passo',     c = '1;33';      % giallo grassetto
            case 'risultato', c = '1;32';      % verde grassetto
            case 'avviso',    c = '1;31';      % rosso grassetto
            otherwise,        c = '0';
        end
        e = char(27);
        righe = strsplit(corpo, sprintf('\n'));
        righe = cellfun(@(r) [e '[' c 'm' r e '[0m'], righe, 'UniformOutput', false);
        fprintf('%s%s%s', lead, strjoin(righe, sprintf('\n')), tail);
end
end

function m = marca()
m = '@@ROSSO@@';
end

function ristampa(testo)
% stampa testo catturato: le righe marcate vanno in rosso (stderr, MATLAB)
m = marca();
if isempty(strfind(testo, m))
    fprintf('%s', testo);
    return
end
righe = strsplit(testo, sprintf('\n'));
for k = 1:numel(righe)
    r = righe{k};
    if k < numel(righe), nl = sprintf('\n'); else, nl = ''; end
    if strncmp(r, m, numel(m))
        fprintf(2, '%s%s', r(numel(m)+1:end), nl);
    else
        fprintf('%s%s', r, nl);
    end
end
end
