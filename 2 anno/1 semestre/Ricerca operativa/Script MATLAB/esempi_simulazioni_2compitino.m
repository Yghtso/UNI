%% ESEMPI: le 5 simulazioni del 2° compitino (Esercizi/2 compitino)
% Ogni sezione risolve un esercizio; i risultati attesi sono nei commenti e
% coincidono con i PDF delle soluzioni. Esegui una sezione alla volta con
% Ctrl+Invio (sezione corrente) per leggere bene l'output.

if exist('OCTAVE_VERSION', 'builtin'), pkg load symbolic; end   % solo per Octave
syms x1 x2 real
archi = [1 2; 1 3; 2 3; 2 4; 2 6; 3 4; 3 5; 3 6; 4 6; 5 6];

%% ===================== SIMULAZIONE 1 =====================
c = [2 9 5 7 5 7 5 2 5 7]; u = [6 5 11 10 9 9 11 3 4 3]; b = [-7 -5 -5 5 5 7];
reti_simplesso(archi, c, u, b, [1 2; 1 3; 2 4; 2 6; 3 5], [5 6], 2);   % ottimo finale 113
%% Sim 1 - Dijkstra e flusso massimo
reti_dijkstra(archi, c, 1);                                   % T = (1,2)(2,3)(2,4)(2,6)(3,5)
reti_flusso_massimo(archi, u, 1, 6, [4 3 0 4 0 0 3 0 4 3 7]);  % flusso massimo 11, taglio {1}
%% Sim 1 - PNL (punti calcolati dallo script)
o = struct(); o.punti = [];
pnl_lkkt(-4*x1 + x2^2, [x1^2 + x2^2 - 5; 4*x1 + x2^2 - 8], [], [x1 x2], o);
%% Sim 1 - gradiente proiettato, Frank-Wolfe, (3,4) ottimo?
A = [1 -3; 3 1; -2 3; -2 -1]; bb = [1; 13; 6; -2];
f = x1^2 - 2*x1*x2 - 2*x2;
pnl_gradiente_proiettato(f, [x1 x2], A, bb, [5/2 1/2], 1);
pnl_frank_wolfe(f, [x1 x2], A, bb, [5/2 1/2], 1);
o = struct(); o.punti = sym([3 4]);
pnl_lkkt(f, A*[x1; x2] - bb, [], [x1 x2], o);

%% ===================== SIMULAZIONE 2 =====================
c = [8 8 4 4 9 2 3 10 2 8]; u = [9 12 12 5 11 10 5 5 4 5]; b = [-6 -2 -7 6 2 7];
reti_simplesso(archi, c, u, b, [1 3; 2 6; 3 4; 3 5; 5 6], [3 6], 2);   % ottimo finale 109
%% Sim 2 - Dijkstra e flusso massimo (flusso dato degenere: due basi)
reti_dijkstra(archi, c, 1);
reti_flusso_massimo(archi, u, 1, 6, [4 5 0 4 0 0 5 0 4 5 9]);
%% Sim 2 - capacita' di (1,2) aumentata a 13 (domanda in piu'): flusso massimo 25
u2 = u; u2(1) = 13;
reti_flusso_massimo(archi, u2, 1, 6, []);
%% Sim 2 - PNL (dominio non limitato)
o = struct(); o.punti = [];
pnl_lkkt(2*x1 + x2, [20 - x1^2 - x2^2; x2 - 2*x1], [], [x1 x2], o);
%% Sim 2 - gradiente proiettato e Frank-Wolfe
A = [-3 1; 0 -1; 1 0; 1 3]; bb = [0; 0; 4; 10];
f = x1^2 - 2*x1*x2 + 2*x2^2 - 6*x1;
pnl_gradiente_proiettato(f, [x1 x2], A, bb, [4 0], 1);
pnl_frank_wolfe(f, [x1 x2], A, bb, [4 0], 1);
o = struct(); o.punti = sym([3 1]);
pnl_lkkt(f, A*[x1; x2] - bb, [], [x1 x2], o);

%% ===================== SIMULAZIONE 3 =====================
c = [7 4 3 4 2 9 3 4 6 2]; u = [6 10 6 5 10 12 5 3 11 6]; b = [-5 -7 -4 7 3 6];
reti_simplesso(archi, c, u, b, [1 2; 2 3; 2 6; 3 4; 3 5], [2 4; 3 6], 2);  % ottimo 88, non unico
%% Sim 3 - Dijkstra e flusso massimo (flusso dato non di base)
reti_dijkstra(archi, c, 1);
reti_flusso_massimo(archi, u, 1, 6, [5 4 0 3 2 0 4 0 3 4 9]);   % flusso massimo 16, taglio {1}
%% Sim 3 - PNL con vincolo di uguaglianza
P = [sym([0 2]); [sqrt(sym(3)), sym(1)]; [-sqrt(sym(3)), sym(1)]; [sqrt(sym(3)), -sym(1)]; [-sqrt(sym(3)), -sym(1)]];
o = struct(); o.punti = P;
pnl_lkkt(x1^2 + 2*x2, -x2 - 1, x1^2 + x2^2 - 4, [x1 x2], o);
%% Sim 3 - gradiente proiettato (2 passi) e Frank-Wolfe
A = [-1 0; 0 -1; 1 1; -1 2]; bb = [0; 0; 6; 4];
f = x1^2 - x1*x2 + x2^2 - 4*x1 - 5*x2;
pnl_gradiente_proiettato(f, [x1 x2], A, bb, [1 1], 2);        % (19/7,23/7) poi (17/6,19/6)
pnl_frank_wolfe(f, [x1 x2], A, bb, [1 1], 1);                  % (8/3,10/3)
o = struct(); o.punti = sym([8 10]) / 3;
pnl_lkkt(f, A*[x1; x2] - bb, [], [x1 x2], o);

%% ===================== SIMULAZIONE 4 =====================
c = [7 8 5 5 6 9 4 4 8 3]; u = [9 14 7 10 9 3 5 5 10 8]; b = [-2 -7 -4 0 4 9];
reti_simplesso(archi, c, u, b, [1 3; 2 6; 3 4; 4 6; 5 6], [3 5], 2);   % 98 -> 86 -> 84 (ottimo 82)
%% Sim 4 - Dijkstra (albero unico) e flusso massimo (taglio {1,3})
reti_dijkstra(archi, c, 1);
reti_flusso_massimo(archi, u, 1, 6, [9 5 0 9 0 0 5 0 9 5 14]);
%% Sim 4 - PNL (punti calcolati dallo script)
o = struct(); o.punti = [];
pnl_lkkt(x1^2 + x2, [x1^2 + x2^2 - 4; x2 - 1], [], [x1 x2], o);
%% Sim 4 - gradiente proiettato (si ferma subito) e Frank-Wolfe
A = [1 -3; 3 1; -2 3; -2 -1]; bb = [1; 13; 6; -2];
f = -x1^2 + 4*x1 - x2;
pnl_gradiente_proiettato(f, [x1 x2], A, bb, [7/2 5/2], 1);
pnl_frank_wolfe(f, [x1 x2], A, bb, [7/2 5/2], 1);
o = struct(); o.punti = [sym([7 5]) / 2; sym([0 2])];
pnl_lkkt(f, A*[x1; x2] - bb, [], [x1 x2], o);

%% ===================== SIMULAZIONE 5 =====================
c = [6 7 10 2 9 5 2 4 3 7]; u = [11 9 9 11 4 12 6 3 6 9]; b = [-4 -3 -8 8 5 2];
reti_simplesso(archi, c, u, b, [1 2; 2 3; 3 4; 3 5; 4 6], [2 6], 2);   % base non ammissibile -> correzione
%% Sim 5 - Dijkstra (albero non unico) e flusso massimo (flusso dato non ammissibile)
reti_dijkstra(archi, c, 1);
reti_flusso_massimo(archi, u, 1, 6, [7 6 0 7 0 0 6 0 7 6 13]);  % flusso massimo 19, taglio {1,2,3,4}
%% Sim 5 - PNL con punto non regolare (2,0)
o = struct(); o.punti = [];
pnl_lkkt(x1 + x2^2, [x1^2 + x2^2 - 4; -(x1 - 1)^2 - x2^2 + 1], [], [x1 x2], o);
%% Sim 5 - problema di MASSIMO: gradiente proiettato (2 passi) e Frank-Wolfe
A = [-1 -1; 1 -2; 1 1; -2 1]; bb = [-2; 1; 8; 2];
f = -x1^2 + x1*x2 - x2^2 + 4*x1 + 2*x2;
om = struct('obiettivo', 'max');
pnl_gradiente_proiettato(f, [x1 x2], A, bb, [5/2 11/2], 2, om);  % (13/3,11/3) poi (10/3,8/3)
pnl_frank_wolfe(f, [x1 x2], A, bb, [5/2 11/2], 1, om);           % (13/3,11/3)
