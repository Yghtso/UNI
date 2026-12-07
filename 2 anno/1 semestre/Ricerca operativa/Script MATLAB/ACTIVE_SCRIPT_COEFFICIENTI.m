% Frazioni vanno bene. 
% Una radice va scritta come sqrt(sym(numero))
% con sqrt(numero) lo script si ferma e lo dice, invece di approssimarlo

if exist('OCTAVE_VERSION', 'builtin'), pkg load symbolic; end
clear; clc
syms x1 x2 real


%% ===================== 0. COSA ESEGUIRE E COME STAMPARE =====================


ESEGUI.es1_simplesso_reti       = false;
ESEGUI.es2a_dijkstra            = false;
ESEGUI.es2b_flusso_massimo      = true;
ESEGUI.es3_lkkt                 = false;
ESEGUI.es4_gradiente_proiettato = false;
ESEGUI.es4_frank_wolfe          = false;
ESEGUI.es4_punto_ottimo         = false;   % "il punto ... e' la soluzione ottima?"
STAMPA.colori                   = true;

    
%% ===================== 1. RETE (esercizi 1 e 2) =====================


%               (1 2) (1 3) (2 3) (2 4) (2 6) (3 4) (3 5) (3 6) (4 6) (5 6)
RETE.archi    = [1 2;  1 3;  2 3;  2 4;  2 6;  3 4;  3 5;  3 6;  4 6;  5 6];
RETE.costi    = [  8     8     4     4     9     2     3    10     2     8 ];   % c_ij
RETE.capacita = [  9    12    12     5    11    10     5     5     4     5 ];   % u_ij (Inf = senza capacita)
%  nodi            1  2  3  4  5  6
RETE.bilanci  = [ -6 -2 -7  6  2  7 ];    % b_i = entrante - uscente (offerta < 0, domanda > 0)


%% ===================== ES 1: SIMPLESSO SU RETI =====================


ES1.T = [1 3; 2 6; 3 4; 3 5; 5 6];       % archi dell'albero di copertura
ES1.U = [3 6];                           % archi saturi; [] se U e' vuoto (gli altri archi sono in L)
ES1.npassi = 2;                          % 0 = solo "ammissibile/degenere/ottima?", k = k passi, Inf = fino all'ottimo
ES1.opz.obiettivo = 'min';               % 'min' oppure 'max'
ES1.opz.radice    = 1;                   % nodo con pi = 0 per i potenziali
ES1.opz.correggi  = false;               % base non ammissibile: prova a correggerla spostando un arco tra L e U
ES1.opz.unicita   = true;                % all'ottimo dice se il flusso ottimo e' unico


%% ===================== ES 2a: DIJKSTRA =====================


ES2a.radice = 1;                         % nodo di partenza dell'albero dei cammini minimi


%% ===================== ES 2b: FLUSSO MASSIMO =====================


ES2b.s = 1;                              % sorgente (partenza)
ES2b.t = 6;                              % pozzo (arrivo)
% Flusso dato dal testo: un valore per arco + l'ultimo x_ts = valore del flusso
% m + 1 componenti. [] = nessun flusso dato (solo FFEK da zero).
%        (1 2) (1 3) (2 3) (2 4) (2 6) (3 4) (3 5) (3 6) (4 6) (5 6) (6 1)
ES2b.x = [  4     5     0     4     0     0     5     0     4     5     9 ];
ES2b.opz.npassi = 1;                     % passi del simplesso dal flusso dato (Inf = fino all'ottimo, 0 = nessuno)
% Base per il passo del simplesso, SOLO se il flusso dato e' degenere (< di n-1 archi con 0 < x < u)
% lo script elenca tutti gli alberi T possibili
%   []  = usa il primo dell'elenco
%   ES2b.opz.base = struct('T', [1 2; 1 3; 2 4; 5 6; 6 1], 2'U', [3 5; 4 6]);
ES2b.opz.base = [];
% Da dove parte FFEK:
%   'dato'     = dal flusso dato (quello che chiede il compito: "a partire dal flusso dato")
%   'zero'     = dal flusso nullo x = 0 (se il testo dice "partendo dal flusso nullo")
%   'entrambi' = fa tutte e due le versioni (il flusso massimo e il taglio sono gli stessi)
ES2b.opz.ffek = 'entrambi';


%% ===================== ES 3: LKKT (coefficienti) =====================


% D = { g_i(x) <= 0, h_j(x) = 0 }: scrivi ogni vincolo nella forma "... <= 0" o "... = 0".
%                x1^2  x1*x2  x2^2   x1    x2   costante
ES3.f        = [   0     0      1    -4     0      0 ];
ES3.g        = [   1     0      1     0     0     -5 ;     % <= 0
                   0     0      1     4     0     -8 ];    % <= 0
ES3.h        = [                                     ];    % = 0, [] se non ci sono
% Punti da classificare, scritti come nel testo (frazioni e sqrt ammesse).
% {} = nessun punto dato, trova lui tutti i punti LKKT
ES3.punti = {};
% IN ALTERNATIVA USO QUESTO FORMATO :
% ES3.punti = {'(1, 0)', '(-2, 0)', '(0, 2)', '(0, -2)', '(-1/6, sqrt(143)/6)', '(-1/6, -sqrt(143)/6)'};
% Punti dove cercare una direzione di ascesa e una di discesa ammissibili; {} = nessuno.
ES3.direzioni = {'(1, 2)'};
% D compatto (chiuso e limitato)
% [] = lo decide lo script (prova punti lontanissimi),
% true/false = lo imponi tu.
ES3.compatto = true;
% Riquadro [a, b] x [a, b] dove lo script fa il CONTROLLO NUMERICO (prova tanti punti
% ammissibili e confronta con i risultati teorici). Non cambia i calcoli esatti: serve
% solo da riprova. Se D esce dal riquadro lo script lo segnala: allora allargalo.
ES3.box = [-10 10];


%% ===================== ES 4: GRADIENTE PROIETTATO E FRANK-WOLFE =====================


%                 x1^2  x1*x2  x2^2   x1    x2   costante
ES4.f        = [    1    -2      0     0    -2      0 ];
% Poliedro P = { x : A x <= b }: una riga per vincolo
%           a1    a2     b
ES4.Ab = [   1    -3     1 ;      % (1)  a1*x1 + a2*x2 <= b
             3     1    13 ;      % (2)
            -2     3     6 ;      % (3)
            -2    -1    -2 ];     % (4)
ES4.x0 = [5/2 1/2];                      % punto di partenza (in frazioni non approssimazioni 1.667)
ES4.obiettivo = 'min';                   % 'min' oppure 'max' (vale per entrambi i metodi)
ES4.npassi_gradiente_proiettato = 1;
ES4.npassi_frank_wolfe          = 1;
ES4.punto_ottimo = [3 4];                % "il punto (4,5) e' ottimo?"; [] = salta
ES4.npassi_gp_dal_punto = 0;             % in piu': passi di gradiente proiettato da quel punto (0 = no)


%% ===================== ESECUZIONE (non serve modificare) =====================


vars = [x1 x2];
ES3.vars = vars;
ES3.f = ro_quad(ES3.f, vars);
ES3.g = ro_quad(ES3.g, vars);
ES3.h = ro_quad(ES3.h, vars);
ES4.f = ro_quad(ES4.f, vars);
ES4.A = ES4.Ab(:, 1:2); ES4.b = ES4.Ab(:, 3);
R = ro_compito(ESEGUI, RETE, ES1, ES2a, ES2b, ES3, ES4, STAMPA);

