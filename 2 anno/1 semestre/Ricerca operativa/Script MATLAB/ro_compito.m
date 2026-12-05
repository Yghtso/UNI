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

if ESEGUI.es1_simplesso_reti
    ro_stile('esercizio', 'Esercizio 1 - simplesso su reti');
    R.es1 = reti_simplesso(RETE.archi, RETE.costi, RETE.capacita, RETE.bilanci, ...
                           ES1.T, ES1.U, ES1.npassi, ro_senza_vuoti(ES1.opz));
    ro_stile('fine', 'esercizio 1');
end
if ESEGUI.es2a_dijkstra
    ro_stile('esercizio', 'Esercizio 2a - Dijkstra');
    R.es2a = reti_dijkstra(RETE.archi, RETE.costi, ES2a.radice);
    ro_stile('fine', 'esercizio 2a');
end
if ESEGUI.es2b_flusso_massimo
    ro_stile('esercizio', 'Esercizio 2b - flusso massimo');
    R.es2b = reti_flusso_massimo(RETE.archi, RETE.capacita, ES2b.s, ES2b.t, ES2b.x, ro_senza_vuoti(ES2b.opz));
    ro_stile('fine', 'esercizio 2b');
end
if ESEGUI.es3_lkkt
    ro_stile('esercizio', 'Esercizio 3 - LKKT');
    o3 = struct();
    o3.punti = ro_punti(ES3.punti);                         % {} / [] = trova i punti LKKT
    if ~isempty(ES3.direzioni), o3.direzioni = ro_punti(ES3.direzioni); end
    if ~isempty(ES3.compatto), o3.compatto = ES3.compatto; end
    if ~isempty(ES3.box), o3.box = ES3.box; end
    R.es3 = pnl_lkkt(ES3.f, ES3.g, ES3.h, vars, o3);
    ro_stile('fine', 'esercizio 3');
end
o4 = struct('obiettivo', ES4.obiettivo);
if ESEGUI.es4_gradiente_proiettato
    ro_stile('esercizio', 'Esercizio 4 - gradiente proiettato');
    R.es4_gp = pnl_gradiente_proiettato(ES4.f, vars, ES4.A, ES4.b, ES4.x0, ES4.npassi_gradiente_proiettato, o4);
    ro_stile('fine', 'gradiente proiettato');
end
if ESEGUI.es4_frank_wolfe
    ro_stile('esercizio', 'Esercizio 4 - Frank-Wolfe');
    R.es4_fw = pnl_frank_wolfe(ES4.f, vars, ES4.A, ES4.b, ES4.x0, ES4.npassi_frank_wolfe, o4);
    ro_stile('fine', 'Frank-Wolfe');
end
if ESEGUI.es4_punto_ottimo && ~isempty(ES4.punto_ottimo)
    P = ro_punti(ES4.punto_ottimo);
    ro_stile('esercizio', sprintf('Esercizio 4 - il punto %s e'' ottimo?', ro_sym2str(P(1, :))));
    o = struct('punti', P);
    if ~isempty(ES3.box), o.box = ES3.box; end
    R.es4_ott = pnl_lkkt(ES4.f, ES4.A * vars.' - ES4.b(:), [], vars, o);
    if ES4.npassi_gp_dal_punto > 0
        R.es4_gp2 = pnl_gradiente_proiettato(ES4.f, vars, ES4.A, ES4.b, P(1, :), ES4.npassi_gp_dal_punto, o4);
    end
    ro_stile('fine', 'punto ottimo');
end
end

function s = segno(v)
if v < 0, s = '-'; else, s = '+'; end
end
