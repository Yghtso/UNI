%% ACTIVE_SCRIPT_GENERICO: il compito intero, PNL con funzioni QUALSIASI
% Come la prima versione: f, g, h si scrivono come espressioni in x1, x2
% (anche non quadratiche: exp, log, x1^3, ...). Per le sole quadratiche
% e' piu' comodo ACTIVE_SCRIPT_COEFFICIENTI.m.
%
% I valori di default sono quelli della simulazione del 2-12-26.
% Cambia SOLO le sezioni da 0 a 4, poi premi F5.

if exist('OCTAVE_VERSION', 'builtin'), pkg load symbolic; end
clear; clc
syms x1 x2 real                % variabili dei problemi PNL (es. 3 e 4)


%% ===================== 0. COSA ESEGUIRE E COME STAMPARE =====================
ESEGUI.es1_simplesso_reti       = true;
ESEGUI.es2a_dijkstra            = false;
ESEGUI.es2b_flusso_massimo      = false;
ESEGUI.es3_lkkt                 = false;
ESEGUI.es4_gradiente_proiettato = false;
ESEGUI.es4_frank_wolfe          = false;
ESEGUI.es4_punto_ottimo         = false;   % "il punto ... e' la soluzione ottima?"
STAMPA.colori = true;                     % false = testo semplice (meglio se salvi l'output con diary)


%% ===================== 1. RETE (esercizi 1 e 2) =====================
RETE.archi    = [1 2; 1 3; 2 3; 2 4; 2 6; 3 4; 3 5; 3 6; 4 6; 5 6];
%               (1 2) (1 3) (2 3) (2 4) (2 6) (3 4) (3 5) (3 6) (4 6) (5 6)
RETE.costi    = [  8     8     4     3     4     8     9     7     4     8 ];   % c_ij
RETE.capacita = [ 12     5    11     5    11    11     8     8    12     4 ];   % u_ij (Inf = senza capacita')
%  nodi            1  2  3  4  5  6
RETE.bilanci  = [ -5 -3 -6  4  4  6 ];    % b_i = entrante - uscente (offerta < 0, domanda > 0)


%% ===================== ES 1: SIMPLESSO SU RETI =====================
ES1.T = [1 2; 2 3; 3 4; 3 5; 4 6];
ES1.U = [1 3];                           % [] se U e' vuoto
ES1.npassi = 2;                          % 0 = solo analisi della base, k = k passi, Inf = fino all'ottimo
ES1.opz.obiettivo = 'min';               % 'min' oppure 'max'
ES1.opz.radice    = 1;                   % nodo con pi = 0 per i potenziali
ES1.opz.correggi  = true;                % base non ammissibile: prova a correggerla spostando un arco tra L e U
ES1.opz.unicita   = true;                % all'ottimo dice se il flusso ottimo e' unico


%% ===================== ES 2a: DIJKSTRA =====================
ES2a.radice = 1;


%% ===================== ES 2b: FLUSSO MASSIMO =====================
ES2b.s = 1;                              % sorgente
ES2b.t = 6;                              % pozzo
%        (1 2) (1 3) (2 3) (2 4) (2 6) (3 4) (3 5) (3 6) (4 6) (5 6) (6 1)
ES2b.x = [  5     4     0     5     0     0     4     0     5     4     9 ];   % [] = nessun flusso dato
ES2b.opz.npassi = 1;                     % passi del simplesso dal flusso dato
ES2b.opz.ffek   = 'dato';                % FFEK da: 'dato', 'zero' (flusso nullo) o 'entrambi'
ES2b.opz.base   = [];                    % solo flusso degenere: struct('T', [...], 'U', [...]); [] = la prima


%% ===================== ES 3: LKKT =====================
% D = { g_i(x) <= 0, h_j(x) = 0 }. Scrivi ogni vincolo nella forma "<= 0".
ES3.f = -x1 + 3*x2^2;
ES3.g = [x1^2 + x2^2 - 4;                % g1 <= 0
         4*x1 + x2^2 - 4];               % g2 <= 0
ES3.h = [];                              % uguaglianze h_j = 0; [] se non ci sono
% Punti: come testo (anche con sqrt) oppure righe simboliche; {} = trovali tutti.
ES3.punti = {'(1, 0)', '(-2, 0)', '(0, 2)', '(0, -2)', '(-1/6, sqrt(143)/6)', '(-1/6, -sqrt(143)/6)'};
ES3.direzioni = {'(-2, 0)'};             % {} = nessuno
ES3.compatto  = [];                      % [] = test automatico, true/false = lo imponi tu
ES3.box       = [-10 10];                % riquadro del controllo numerico


%% ===================== ES 4: GRADIENTE PROIETTATO E FRANK-WOLFE =====================
ES4.f  = -2*x1^2 - 10*x1*x2 + 4*x1 + 10*x2;
ES4.A  = [-1 -2; -4 3; 3 -2; 2 1];       % P = { A x <= b }
ES4.b  = [-3; -1; 9; 13];
ES4.x0 = [5/3 2/3];
ES4.obiettivo = 'min';                   % 'min' oppure 'max'
ES4.npassi_gradiente_proiettato = 1;
ES4.npassi_frank_wolfe          = 1;
ES4.punto_ottimo = [4 5];                % [] = salta
ES4.npassi_gp_dal_punto = 2;


%% ===================== ESECUZIONE (non serve modificare) =====================
ES3.vars = [x1 x2];
R = ro_compito(ESEGUI, RETE, ES1, ES2a, ES2b, ES3, ES4, STAMPA);
