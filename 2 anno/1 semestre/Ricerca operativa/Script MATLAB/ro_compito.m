function R = ro_compito(ESEGUI, RETE, ES1, ES2a, ES2b, ES3, ES4, STAMPA)
%RO_COMPITO  Esegue gli esercizi del compito con le impostazioni di
%   ACTIVE_SCRIPT (versione coefficienti o generica). Non serve chiamarla a mano.
%   ES3.f, ES3.g, ES3.h, ES4.f sono gia' espressioni simboliche in x1, x2.

if nargin < 8 || isempty(STAMPA), STAMPA = struct('colori', true); end
ro_stile('colori', STAMPA.colori);
vars = ES3.vars;
R = struct();

% ---------- riepilogo dei dati PNL (per controllare cosa e' stato inserito) ----------
if ESEGUI.es3_lkkt || ESEGUI.es4_gradiente_proiettato || ESEGUI.es4_frank_wolfe || ESEGUI.es4_punto_ottimo
    ro_stile('titolo', '\n================ DATI PNL INSERITI (controlla che siano quelli del testo) ================\n');
    if ESEGUI.es3_lkkt
        fprintf('Es. 3:  f(x) = %s\n', ro_sym2str(ES3.f));
        for i = 1:numel(ES3.g), fprintf('        g%d(x) = %s <= 0\n', i, ro_sym2str(ES3.g(i))); end
        for j = 1:numel(ES3.h), fprintf('        h%d(x) = %s = 0\n', j, ro_sym2str(ES3.h(j))); end
    end
    if ESEGUI.es4_gradiente_proiettato || ESEGUI.es4_frank_wolfe || ESEGUI.es4_punto_ottimo
        fprintf('Es. 4:  %s f(x) = %s su P = { A x <= b }\n', ES4.obiettivo, ro_sym2str(ES4.f));
        for i = 1:size(ES4.A, 1)
            fprintf('        (%d)  %s x1 %s %s x2 <= %s\n', i, ro_num(ES4.A(i, 1)), segno(ES4.A(i, 2)), ro_num(abs(ES4.A(i, 2))), ro_num(ES4.b(i)));
        end
        fprintf('        x0 = %s\n', ro_sym2str(ro_sym(ES4.x0)));
    end
end

% Ogni esercizio viene calcolato "in silenzio" (evalc): poi si stampano prima
% i RISULTATI (tabelle del compito, risposte) e dopo lo SVOLGIMENTO.
if ~isfield(STAMPA, 'riassunto'), STAMPA.riassunto = 'inizio'; end   % 'inizio' / 'fine' / 'solo' / 'diretto'
% 'diretto': niente evalc, lo svolgimento si vede mentre calcola e i RISULTATI
% vengono stampati in fondo
diretto = strcmpi(STAMPA.riassunto, 'diretto');
esegui([], [], diretto);
ES = {};   % {titolo, risultati, svolgimento}
if ESEGUI.es1_simplesso_reti
    [ES(end+1, :), R.es1] = esegui('Esercizio 1 - simplesso su reti', ...
        @() reti_simplesso(RETE.archi, RETE.costi, RETE.capacita, RETE.bilanci, ES1.T, ES1.U, ES1.npassi, ro_senza_vuoti(ES1.opz)));
end
if ESEGUI.es2a_dijkstra
    [ES(end+1, :), R.es2a] = esegui('Esercizio 2a - Dijkstra', @() reti_dijkstra(RETE.archi, RETE.costi, ES2a.radice));
end
if ESEGUI.es2b_flusso_massimo
    [ES(end+1, :), R.es2b] = esegui('Esercizio 2b - flusso massimo', ...
        @() reti_flusso_massimo(RETE.archi, RETE.capacita, ES2b.s, ES2b.t, ES2b.x, ro_senza_vuoti(ES2b.opz)));
end
if ESEGUI.es3_lkkt
    o3 = struct();
    o3.punti = ro_punti(ES3.punti);                         % {} / [] = trova i punti LKKT
    if ~isempty(ES3.direzioni), o3.direzioni = ro_punti(ES3.direzioni); end
    if ~isempty(ES3.compatto), o3.compatto = ES3.compatto; end
    if ~isempty(ES3.box), o3.box = ES3.box; end
    if isempty(o3.punti)
        fprintf('(es. 3: cerco da solo i punti LKKT, con radici brutte puo'' volerci qualche minuto)\n');
    end
    [ES(end+1, :), R.es3] = esegui('Esercizio 3 - LKKT', @() pnl_lkkt(ES3.f, ES3.g, ES3.h, vars, o3));
end
o4 = struct('obiettivo', ES4.obiettivo);
if ESEGUI.es4_gradiente_proiettato
    [ES(end+1, :), R.es4_gp] = esegui('Esercizio 4 - gradiente proiettato', ...
        @() pnl_gradiente_proiettato(ES4.f, vars, ES4.A, ES4.b, ES4.x0, ES4.npassi_gradiente_proiettato, o4));
end
if ESEGUI.es4_frank_wolfe
    [ES(end+1, :), R.es4_fw] = esegui('Esercizio 4 - Frank-Wolfe', ...
        @() pnl_frank_wolfe(ES4.f, vars, ES4.A, ES4.b, ES4.x0, ES4.npassi_frank_wolfe, o4));
end
if ESEGUI.es4_punto_ottimo && ~isempty(ES4.punto_ottimo)
    P = ro_punti(ES4.punto_ottimo);
    completo = ~isfield(ES4, 'lkkt_completo') || ES4.lkkt_completo;
    [ES(end+1, :), R.es4_ott] = esegui(sprintf('Esercizio 4 - il punto %s e'' ottimo?', ro_sym2str(P(1, :))), ...
        @() punto_ottimo(ES4, ES3, vars, P, o4, completo));
end

% ---------- stampa ----------
ro_risultati('stop');
nE = size(ES, 1);
if diretto
    stampa_risultati(ES);
    return
end
if any(strcmpi(STAMPA.riassunto, {'inizio', 'solo'}))
    stampa_risultati(ES);
end
if ~strcmpi(STAMPA.riassunto, 'solo')
    ro_stile('esercizio', 'SVOLGIMENTO (per cercare gli errori)');
    for k = 1:nE
        ro_stile('esercizio', ES{k, 1});
        ro_stile('ristampa', ES{k, 3});
        ro_stile('fine', ES{k, 1});
    end
end
if strcmpi(STAMPA.riassunto, 'fine')
    stampa_risultati(ES);
end
end

function stampa_risultati(ES)
ro_stile('esercizio', 'RISULTATI (da controllare per primi)');
for k = 1:size(ES, 1)
    ro_stile('titolo', '\n======== %s ========\n', upper(ES{k, 1}));
    if iscell(ES{k, 2})
        ro_risultati('stampa', ES{k, 2});
    else
        ro_stile('ristampa', ES{k, 2});
    end
end
ro_stile('fine', 'risultati');
end

function [riga, Rk] = esegui(titolo, fun, imposta)
% calcola un esercizio catturando l'output; restituisce {titolo, risultati, svolgimento}
persistent diretto
if nargin == 3, diretto = imposta; riga = []; Rk = []; return; end
Rk = [];
if diretto
    % stampa dal vivo, raccoglie solo i risultati (lista) per il riepilogo finale
    ro_stile('esercizio', titolo);
    ro_risultati('reset');
    try
        Rk = fun();
    catch err
        ro_stile('avviso', 'ERRORE: %s\n', err.message);
    end
    ro_stile('fine', titolo);
    riga = {titolo, ro_risultati('prendi'), ''};
    return
end
fprintf('%s ... ', titolo); drawnow;
ro_risultati('reset');
ro_stile('cattura', true);
try
    svolg = evalc('Rk = fun();');
catch err
    svolg = sprintf('ERRORE: %s\n', err.message);
    ro_risultati('avviso', 'ERRORE durante il calcolo: %s', err.message);
end
ris = evalc('ro_risultati(''stampa'');');
ro_stile('cattura', false);
if ro_risultati('vuoto'), ris = sprintf('(nessun risultato raccolto: vedi lo svolgimento)\n'); end
fprintf('fatto\n');
riga = {titolo, ris, svolg};
end

function Rk = punto_ottimo(ES4, ES3, vars, P, o4, completo)
% prima i "trucchi" della lezione, poi (riprova) il calcolo LKKT completo
Rk = struct();
Rk.rapido = pnl_ottimo_poliedro(ES4.f, vars, ES4.A, ES4.b, P(1, :), o4);
if completo
    ro_stile('titolo', '\n---------------- Riprova: LKKT completo ----------------\n');
    o = struct('punti', P);
    if ~isempty(ES3.box), o.box = ES3.box; end
    ro_risultati('off');
    Rk.lkkt = pnl_lkkt(ES4.f, ES4.A * vars.' - ES4.b(:), [], vars, o);
    ro_risultati('on');
    confronta(Rk.rapido, Rk.lkkt.info{1}, strcmpi(ES4.obiettivo, 'max'));
end
if ES4.npassi_gp_dal_punto > 0
    ro_risultati('riga', 'Gradiente proiettato da %s:', ro_sym2str(P(1, :)));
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
    ro_stile('risultato', 'Riprova LKKT completo: conferma (%s).\n', Rr.ottimo);
    ro_risultati('riga', 'Riprova LKKT completo: conferma.');
else
    ro_stile('avviso', 'ATTENZIONE: risposta rapida (%s) e LKKT completo NON coincidono: ricontrollare.\n', Rr.ottimo);
end
end

function s = segno(v)
if v < 0, s = '-'; else, s = '+'; end
end
