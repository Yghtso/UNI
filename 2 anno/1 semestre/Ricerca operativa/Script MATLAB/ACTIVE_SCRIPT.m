%% ACTIVE_SCRIPT: il compito intero, con TUTTE le impostazioni in un solo posto
% Per un compito nuovo cambia SOLO le sezioni da 0 a 4 (dati e impostazioni),
% poi premi F5. La sezione "ESECUZIONE" in fondo non va toccata.

if exist('OCTAVE_VERSION', 'builtin'), pkg load symbolic; end
clear; clc
syms x1 x2 real                % variabili dei problemi PNL (es. 3 e 4)


%% ===================== 0. COSA ESEGUIRE =====================
% true = esegue l'esercizio, false = lo salta.
ESEGUI.es1_simplesso_reti      = true;
ESEGUI.es2a_dijkstra           = true;
ESEGUI.es2b_flusso_massimo     = true;
ESEGUI.es3_lkkt                = true;
ESEGUI.es4_gradiente_proiettato = true;
ESEGUI.es4_frank_wolfe         = true;
ESEGUI.es4_punto_ottimo        = true;   % "il punto ... e' la soluzione ottima?"


%% ===================== 1. RETE (esercizi 1 e 2) =====================
% Un arco per riga (i, j), in ordine lessicografico come nel testo.
RETE.archi    = [1 2; 1 3; 2 3; 2 4; 2 6; 3 4; 3 5; 3 6; 4 6; 5 6];
RETE.costi    = [ 8    8    4    3    4    8    9    7    4    8 ];   % c_ij, stesso ordine degli archi
RETE.capacita = [ 12   5    11   5    11   11   8    8    12   4 ];   % u_ij (Inf = arco senza capacita')
% nodi relativi   1  2  3  4  5  6
RETE.bilanci  = [-5 -3 -6  4  4  6];             % b_i = entrante - uscente (offerta < 0, domanda > 0)


%% ===================== ES 1: SIMPLESSO SU RETI =====================
ES1.T = [1 2; 2 3; 3 4; 3 5; 4 6];
ES1.U = [1 3];                     % [] se U e' vuoto
ES1.npassi = 2;                    % 0 = solo "la base e' ammissibile/degenere/ottima?"
                                   % k = k passi,  Inf = fino all'ottimo
ES1.opz.obiettivo = 'min';         % 'min' oppure 'max'
ES1.opz.radice    = 1;             % nodo con pi = 0 per i potenziali
ES1.opz.correggi  = true;          % base non ammissibile: prova a correggerla spostando un arco tra L e U
ES1.opz.unicita   = true;          % all'ottimo dice se il flusso ottimo e' unico


%% ===================== ES 2a: DIJKSTRA =====================
% Usa RETE.archi e RETE.costi (cammini minimi, costi >= 0).
ES2a.radice = 1;                   % nodo di partenza dell'albero dei cammini minimi


%% ===================== ES 2b: FLUSSO MASSIMO =====================
% Usa RETE.archi e RETE.capacita.
ES2b.s = 1;                        % sorgente (partenza)
ES2b.t = 6;                        % pozzo (arrivo)
% Flusso dato dal testo: m componenti + l'ultima x_ts = valore del flusso
% (come nel compito: n + 1 componenti l'ultima e' x_ts). [] = nessun flusso dato.
%        (1 2) (1 3) (2 3) (2 4) (2 6) (3 4) (3 5) (3 6) (4 6) (5 6) (6 1)
ES2b.x = [ 5     4     0     5     0     0     4     0     5     4     9 ];
ES2b.opz.npassi = 1;               % passi del simplesso dal flusso dato (Inf = fino all'ottimo, 0 = nessuno)
ES2b.opz.ffek   = 'dato';          % FFEK parte da: 'dato', 'zero' (flusso nullo) o 'entrambi'
ES2b.opz.base   = [];              % flusso dato degenere: scegli la base, es. struct('T', [1 2; ...], 'U', [...])
                                   % [] = la sceglie lo script (la prima, e le elenca tutte)


%% ===================== ES 3: LKKT =====================
% min/max f su D = { g_i(x) <= 0, h_j(x) = 0 }. Scrivi ogni vincolo nella forma "<= 0".
ES3.f = -x1 + 3*x2^2;
ES3.g = [x1^2 + x2^2 - 4;          % gi <= 0
         4*x1 + x2^2 - 4];
ES3.h = [];                        % vincoli di uguaglianza h_j = 0; [] se non ci sono
% Punti da classificare: una riga per punto, sempre con valori simbolici esatti
% (sym(...), sqrt(sym(...))). [] = lo script trova da solo tutti i punti LKKT.
ES3.opz.punti = [sym([1 0; -2 0; 0 2; 0 -2]);
                 [-sym(1)/6,  sqrt(sym(143))/6];
                 [-sym(1)/6, -sqrt(sym(143))/6]];
ES3.opz.direzioni = [-2 0];        % punti (righe) dove cercare direzioni di ascesa/discesa; [] = nessuno
ES3.opz.compatto  = [];            % true/false se sai gia' se D e' compatto; [] = test automatico
ES3.opz.box       = [-10 10];      % riquadro dei controlli numerici: allargalo se D e' piu' grande


%% ===================== ES 4: GRADIENTE PROIETTATO E FRANK-WOLFE =====================
% Problema su un poliedro P = { x : A x <= b } (una riga di A per vincolo, come nel testo).
ES4.f  = -2*x1^2 - 10*x1*x2 + 4*x1 + 10*x2;
ES4.A  = [-1 -2; -4 3; 3 -2; 2 1];
ES4.b  = [-3; -1; 9; 13];
ES4.x0 = [5/3 2/3];                % punto di partenza (frazioni esatte)
ES4.obiettivo = 'min';             % 'min' oppure 'max' (vale per entrambi i metodi)
ES4.npassi_gradiente_proiettato = 1;
ES4.npassi_frank_wolfe          = 1;
% "Il punto ... e' la soluzione ottima?": LKKT con i vincoli lineari g = A x - b
ES4.punto_ottimo = [4 5];          % punto da controllare (riga); [] = salta
ES4.npassi_gp_dal_punto = 2;       % in piu': passi di gradiente proiettato da quel punto (0 = no)


%% ===================== ESECUZIONE (non serve modificare) =====================
vars = [x1 x2];
o4 = struct('obiettivo', ES4.obiettivo);

if ESEGUI.es1_simplesso_reti
    R1 = reti_simplesso(RETE.archi, RETE.costi, RETE.capacita, RETE.bilanci, ...
                        ES1.T, ES1.U, ES1.npassi, ES1.opz);
end
if ESEGUI.es2a_dijkstra
    R2a = reti_dijkstra(RETE.archi, RETE.costi, ES2a.radice);
end
if ESEGUI.es2b_flusso_massimo
    R2b = reti_flusso_massimo(RETE.archi, RETE.capacita, ES2b.s, ES2b.t, ES2b.x, ro_senza_vuoti(ES2b.opz));
end
if ESEGUI.es3_lkkt
    o3 = ro_senza_vuoti(ES3.opz);
    if ~isfield(o3, 'punti'), o3.punti = []; end      % [] = trova i punti LKKT
    R3 = pnl_lkkt(ES3.f, ES3.g, ES3.h, vars, o3);
end
if ESEGUI.es4_gradiente_proiettato
    R4g = pnl_gradiente_proiettato(ES4.f, vars, ES4.A, ES4.b, ES4.x0, ES4.npassi_gradiente_proiettato, o4);
end
if ESEGUI.es4_frank_wolfe
    R4f = pnl_frank_wolfe(ES4.f, vars, ES4.A, ES4.b, ES4.x0, ES4.npassi_frank_wolfe, o4);
end
if ESEGUI.es4_punto_ottimo && ~isempty(ES4.punto_ottimo)
    o = struct('punti', ro_sym(ES4.punto_ottimo));
    R4o = pnl_lkkt(ES4.f, ES4.A * vars.' - ES4.b, [], vars, o);
    if ES4.npassi_gp_dal_punto > 0
        R4p = pnl_gradiente_proiettato(ES4.f, vars, ES4.A, ES4.b, ES4.punto_ottimo, ES4.npassi_gp_dal_punto, o4);
    end
end
