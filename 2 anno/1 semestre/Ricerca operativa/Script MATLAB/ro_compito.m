function R = ro_compito(ESEGUI, RETE, ES1, ES2a, ES2b, ES3, ES4, STAMPA)
%RO_COMPITO  Esegue gli esercizi del compito con le impostazioni di
%   ACTIVE_SCRIPT (versione coefficienti o generica). Non serve chiamarla a mano.
%   ES3.f, ES3.g, ES3.h, ES4.f sono gia' espressioni simboliche in x1, x2.

if nargin < 8 || isempty(STAMPA), STAMPA = struct('colori', true); end
ro_stile('colori', STAMPA.colori);
vars = ES3.vars;
R = struct();

% Ogni esercizio: DATI (quelli inseriti), TABELLE (risultati da confrontare),
% CALCOLI (tutti i passaggi). STAMPA.riassunto:
%   'inizio' (default) = DATI, TABELLE, CALCOLI      'fine' = DATI, CALCOLI, TABELLE
%   'solo' = DATI, TABELLE                           'diretto' = come 'fine', ma i calcoli
%                                                     si vedono mentre li fa
if ~isfield(STAMPA, 'riassunto') || isempty(STAMPA.riassunto), STAMPA.riassunto = 'inizio'; end
modo = lower(STAMPA.riassunto);
ro_risultati('compito', true);
pulisci = onCleanup(@() ro_risultati('compito', false));

if ESEGUI.es1_simplesso_reti
    t = 'Esercizio 1 - simplesso su reti';
    dati = @() dati_rete(RETE, true, true, ES1.T, ES1.U, ES1.npassi, ES1.opz);
    R.es1 = esegui(t, dati, modo, ...
        @() reti_simplesso(RETE.archi, RETE.costi, RETE.capacita, RETE.bilanci, ES1.T, ES1.U, ES1.npassi, ro_senza_vuoti(ES1.opz)));
end
if ESEGUI.es2a_dijkstra
    t = 'Esercizio 2a - Dijkstra';
    dati = @() dati_dijkstra(RETE, ES2a);
    R.es2a = esegui(t, dati, modo, @() reti_dijkstra(RETE.archi, RETE.costi, ES2a.radice));
end
if ESEGUI.es2b_flusso_massimo
    t = 'Esercizio 2b - flusso massimo';
    dati = @() dati_flusso(RETE, ES2b);
    R.es2b = esegui(t, dati, modo, ...
        @() reti_flusso_massimo(RETE.archi, RETE.capacita, ES2b.s, ES2b.t, ES2b.x, ro_senza_vuoti(ES2b.opz)));
end
if ESEGUI.es3_lkkt
    o3 = struct();
    o3.punti = ro_punti(ES3.punti);                         % {} / [] = trova i punti LKKT
    if ~isempty(ES3.direzioni), o3.direzioni = ro_punti(ES3.direzioni); end
    if ~isempty(ES3.compatto), o3.compatto = ES3.compatto; end
    if ~isempty(ES3.box), o3.box = ES3.box; end
    dati = @() dati_lkkt(ES3, o3);
    R.es3 = esegui('Esercizio 3 - LKKT', dati, modo, @() pnl_lkkt(ES3.f, ES3.g, ES3.h, vars, o3));
end
o4 = struct('obiettivo', ES4.obiettivo);
if ESEGUI.es4_gradiente_proiettato
    dati = @() dati_poliedro(ES4, sprintf('x0 = %s, passi: %s', ro_sym2str(ro_sym(ES4.x0)), ro_num(ES4.npassi_gradiente_proiettato)));
    R.es4_gp = esegui('Esercizio 4 - gradiente proiettato', dati, modo, ...
        @() pnl_gradiente_proiettato(ES4.f, vars, ES4.A, ES4.b, ES4.x0, ES4.npassi_gradiente_proiettato, o4));
end
if ESEGUI.es4_frank_wolfe
    dati = @() dati_poliedro(ES4, sprintf('x0 = %s, passi: %s', ro_sym2str(ro_sym(ES4.x0)), ro_num(ES4.npassi_frank_wolfe)));
    R.es4_fw = esegui('Esercizio 4 - Frank-Wolfe', dati, modo, ...
        @() pnl_frank_wolfe(ES4.f, vars, ES4.A, ES4.b, ES4.x0, ES4.npassi_frank_wolfe, o4));
end
if ESEGUI.es4_punto_ottimo && ~isempty(ES4.punto_ottimo)
    P = ro_punti(ES4.punto_ottimo);
    completo = ~isfield(ES4, 'lkkt_completo') || ES4.lkkt_completo;
    extra = sprintf('punto: %s', ro_sym2str(P(1, :)));
    if ES4.npassi_gp_dal_punto > 0, extra = sprintf('%s, passi di gradiente proiettato: %d', extra, ES4.npassi_gp_dal_punto); end
    dati = @() dati_poliedro(ES4, extra);
    R.es4_ott = esegui(sprintf('Esercizio 4 - %s e'' ottimo?', ro_sym2str(P(1, :))), dati, modo, ...
        @() punto_ottimo(ES4, ES3, vars, P, o4, completo));
end
ro_risultati('stop');
end

function Rk = esegui(titolo, dati, modo, fun)
% stampa un esercizio: DATI, TABELLE, CALCOLI (nell'ordine scelto)
ro_stile('esercizio', titolo);
ro_stile('sezione', 'DATI');
dati();
drawnow;
Rk = [];
ro_risultati('reset');
if strcmp(modo, 'diretto')
    ro_stile('sezione', 'CALCOLI');
    try
        Rk = fun();
    catch err
        ro_stile('avviso', 'ERRORE: %s\n', err.message);
    end
    L = ro_risultati('prendi');
    ro_stile('sezione', 'TABELLE');
    ro_risultati('stampa', L);
    return
end
ro_stile('cattura', true);
try
    calc = evalc('Rk = fun();');
catch err
    calc = sprintf('ERRORE: %s\n', err.message);
    ro_risultati('avviso', 'ERRORE: %s', err.message);
end
tab = evalc('ro_risultati(''stampa'');');
ro_stile('cattura', false);
if ~strcmp(modo, 'fine')
    ro_stile('sezione', 'TABELLE');
    ro_stile('ristampa', tab);
end
if ~strcmp(modo, 'solo')
    ro_stile('sezione', 'CALCOLI');
    ro_stile('ristampa', calc);
end
if strcmp(modo, 'fine')
    ro_stile('sezione', 'TABELLE');
    ro_stile('ristampa', tab);
end
end

% ---------- DATI ----------
function dati_rete(RETE, costi, capacita, T, U, npassi, opz)
m = size(RETE.archi, 1);
intest = [{'Arco'}, arrayfun(@(k) sprintf('(%d,%d)', RETE.archi(k, 1), RETE.archi(k, 2)), 1:m, 'UniformOutput', false)];
righe = {};
if costi, righe(end+1, :) = [{'c'}, arrayfun(@(v) ro_num(v), RETE.costi(:)', 'UniformOutput', false)]; end
if capacita, righe(end+1, :) = [{'u'}, arrayfun(@(v) ro_num(v), RETE.capacita(:)', 'UniformOutput', false)]; end
ro_tab(intest, righe);
if nargin >= 4
    fprintf('b = %s\n', vecs(RETE.bilanci));
    fprintf('T = %s   U = %s\n', archi_s(T), archi_s(U));
    fprintf('passi: %s', ro_num(npassi));
    if isfield(opz, 'obiettivo') && strcmpi(opz.obiettivo, 'max'), fprintf('   problema di MASSIMO'); end
    fprintf('\n');
end
end

function dati_dijkstra(RETE, ES2a)
dati_rete(RETE, true, false);
fprintf('radice: %d\n', ES2a.radice);
end

function dati_flusso(RETE, ES2b)
dati_rete(RETE, false, true);
fprintf('s = %d, t = %d\n', ES2b.s, ES2b.t);
x = ES2b.x;
if isempty(x)
    fprintf('flusso dato: nessuno\n');
else
    xs = arrayfun(@(v) ro_num(v), x(:)', 'UniformOutput', false);
    if numel(x) == size(RETE.archi, 1) + 1
        fprintf('flusso dato: (%s | x_ts = %s)\n', strjoin(xs(1:end-1), ', '), xs{end});
    else
        fprintf('flusso dato: (%s)\n', strjoin(xs, ', '));
    end
end
o = ES2b.opz;
if isfield(o, 'npassi') && ~isempty(o.npassi), fprintf('passi del simplesso: %s', ro_num(o.npassi)); end
if isfield(o, 'ffek') && ~isempty(o.ffek), fprintf('   FFEK da: %s', o.ffek); end
fprintf('\n');
end

function dati_lkkt(ES3, o3)
fprintf('f(x) = %s\n', ro_sym2str(ES3.f));
for i = 1:numel(ES3.g), fprintf('g%d(x) = %s <= 0\n', i, ro_sym2str(ES3.g(i))); end
for j = 1:numel(ES3.h), fprintf('h%d(x) = %s = 0\n', j, ro_sym2str(ES3.h(j))); end
if isempty(o3.punti)
    fprintf('punti: ricerca automatica (puo'' durare minuti)\n');
else
    fprintf('punti: %s\n', strjoin(arrayfun(@(k) ro_sym2str(o3.punti(k, :)), 1:size(o3.punti, 1), 'UniformOutput', false), '  '));
end
if isfield(o3, 'direzioni')
    fprintf('direzioni in: %s\n', strjoin(arrayfun(@(k) ro_sym2str(o3.direzioni(k, :)), 1:size(o3.direzioni, 1), 'UniformOutput', false), '  '));
end
end

function dati_poliedro(ES4, extra)
fprintf('%s f(x) = %s\n', ES4.obiettivo, ro_sym2str(ES4.f));
for i = 1:size(ES4.A, 1)
    fprintf('(%d)  %s x1 %s %s x2 <= %s\n', i, ro_num(ES4.A(i, 1)), segno(ES4.A(i, 2)), ro_num(abs(ES4.A(i, 2))), ro_num(ES4.b(i)));
end
fprintf('%s\n', extra);
end

function s = vecs(v)
s = ['(', strjoin(arrayfun(@(t) ro_num(t), v(:)', 'UniformOutput', false), ', '), ')'];
end

function s = archi_s(A)
if isempty(A), s = '{}'; return; end
s = strjoin(arrayfun(@(k) sprintf('(%d,%d)', A(k, 1), A(k, 2)), 1:size(A, 1), 'UniformOutput', false), ' ');
end

function Rk = punto_ottimo(ES4, ES3, vars, P, o4, completo)
% prima i "trucchi" della lezione, poi (riprova) il calcolo LKKT completo
Rk = struct();
Rk.rapido = pnl_ottimo_poliedro(ES4.f, vars, ES4.A, ES4.b, P(1, :), o4);
if completo
    ro_stile('titolo', 'Riprova: LKKT completo');
    o = struct('punti', P);
    if ~isempty(ES3.box), o.box = ES3.box; end
    ro_risultati('off');
    Rk.lkkt = pnl_lkkt(ES4.f, ES4.A * vars.' - ES4.b(:), [], vars, o);
    ro_risultati('on');
    confronta(Rk.rapido, Rk.lkkt.info{1}, strcmpi(ES4.obiettivo, 'max'));
end
if ES4.npassi_gp_dal_punto > 0
    Rk.gp = pnl_gradiente_proiettato(ES4.f, vars, ES4.A, ES4.b, P(1, :), ES4.npassi_gp_dal_punto, o4);
end
end

function confronta(Rr, inf, mx)
if mx, glob = inf.maxglob; loc = inf.locmax; else, glob = inf.minglob; loc = inf.locmin; end
switch Rr.ottimo
    case 'SI',     ok = glob;
    case 'NO',     ok = ~glob;
    case 'LOCALE', ok = loc && ~glob;
    otherwise,     ok = true;
end
if ok
    ro_stile('risultato', 'Riprova LKKT completo: conferma (%s)\n', Rr.ottimo);
    ro_risultati('voce', 'Riprova LKKT completo');
    ro_risultati('riga', 'conferma');
else
    ro_stile('avviso', 'ATTENZIONE: risposta rapida (%s) e LKKT completo NON coincidono\n', Rr.ottimo);
end
end

function s = segno(v)
if v < 0, s = '-'; else, s = '+'; end
end
