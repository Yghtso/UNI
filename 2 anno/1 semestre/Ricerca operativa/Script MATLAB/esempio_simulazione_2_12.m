%% ESEMPIO: simulazione del compitino del 2-12-26 (tutti gli esercizi)
% Esegui questo file con F5 (o sezione per sezione con Ctrl+Invio).
% Ogni sezione stampa i passaggi e le tabelle nel formato del compito.
% Risultati attesi (verificati a mano): rete ottimo 118, Dijkstra
% T = (1,2)(1,3)(2,4)(2,6)(3,5), flusso massimo 17 con taglio {1},
% PNL: (1,0) min globale, (-1/6, +-sqrt(143)/6) max globali,
% gradiente proiettato -> (8/3, 1/6), Frank-Wolfe -> (4,5), (4,5) non ottimo.

if exist('OCTAVE_VERSION', 'builtin'), pkg load symbolic; end   % solo per Octave
clc

%% Dati della rete (esercizi 1 e 2)
archi = [1 2; 1 3; 2 3; 2 4; 2 6; 3 4; 3 5; 3 6; 4 6; 5 6];
c     = [8 8 4 3 4 8 9 7 4 8];          % costi
u     = [12 5 11 5 11 11 8 8 12 4];     % capacita'
b     = [-5 -3 -6 4 4 6];               % bilanci (entrante - uscente)

%% Esercizio 1: T = (1,2)(2,3)(3,4)(3,5)(4,6), U = (1,3); il flusso e' ottimo? due passi
T = [1 2; 2 3; 3 4; 3 5; 4 6];
U = [1 3];
R1 = reti_simplesso(archi, c, u, b, T, U, 2);
% Per andare fino all'ottimo:   reti_simplesso(archi, c, u, b, T, U, Inf);
% Per un problema di massimo:   reti_simplesso(archi, c, u, b, T, U, 2, struct('obiettivo', 'max'));

%% Esercizio 2a: Dijkstra con radice 1
R2a = reti_dijkstra(archi, c, 1);

%% Esercizio 2b: flusso massimo da 1 a 6 partendo dal flusso dato (11 componenti, l'ultima e' x61)
x = [5 4 0 5 0 0 4 0 5 4 9];
R2b = reti_flusso_massimo(archi, u, 1, 6, x);
% Varianti: struct('npassi', Inf) per arrivare all'ottimo col simplesso,
%           struct('ffek', 'entrambi') per FFEK sia dal flusso dato sia da quello nullo.

%% Esercizio 3: LKKT
syms x1 x2 real
f = -x1 + 3*x2^2;
g = [x1^2 + x2^2 - 4;          % g1 <= 0
     4*x1 + x2^2 - 4];         % g2 <= 0
h = [];                        % nessun vincolo di uguaglianza
% punti dati dal testo (una riga per punto, valori simbolici esatti)
P = [sym([1 0; -2 0; 0 2; 0 -2]);
     [-sym(1)/6,  sqrt(sym(143))/6];
     [-sym(1)/6, -sqrt(sym(143))/6]];
opz = struct();
opz.punti = P;                 % lascia [] per farli CALCOLARE allo script
opz.direzioni = [-2 0];        % punto in cui cercare direzioni di ascesa/discesa
R3 = pnl_lkkt(f, g, h, [x1 x2], opz);

%% Esercizio 4: gradiente proiettato e Frank-Wolfe
f4 = -2*x1^2 - 10*x1*x2 + 4*x1 + 10*x2;
A  = [-1 -2; -4 3; 3 -2; 2 1];
bb = [-3; -1; 9; 13];
x0 = [5/3 2/3];
R4g = pnl_gradiente_proiettato(f4, [x1 x2], A, bb, x0, 1);
R4f = pnl_frank_wolfe(f4, [x1 x2], A, bb, x0, 1);
% "Il punto (4,5) e' la soluzione ottima?": LKKT con i vincoli lineari g = A x - b
gl = A * [x1; x2] - bb;
o4 = struct(); o4.punti = sym([4 5]);
R4o = pnl_lkkt(f4, gl, [], [x1 x2], o4);
% oppure: un passo di gradiente proiettato da (4,5) (si ferma se e' LKKT)
R4p = pnl_gradiente_proiettato(f4, [x1 x2], A, bb, [4 5], 2);
