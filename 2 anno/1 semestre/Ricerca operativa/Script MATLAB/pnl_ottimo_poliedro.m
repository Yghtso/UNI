function R = pnl_ottimo_poliedro(f, vars, A, b, xbar, opz)
%PNL_OTTIMO_POLIEDRO  "Il punto xbar e' la soluzione ottima?" su P = {x : A x <= b}.
%
%   R = pnl_ottimo_poliedro(f, vars, A, b, xbar)
%   R = pnl_ottimo_poliedro(f, vars, A, b, xbar, opz)
%   opz.obiettivo : 'min' (default) oppure 'max'
%
%   Usa prima i "trucchi" della lezione, ciascuno SOLO dove vale:
%     1. xbar e' ammissibile?
%     2. convessita' di f (hessiana): problema convesso?
%     3. teorema dei vertici: f concava e MIN (oppure f convessa e MAX)
%        -> l'ottimo e' in un vertice: si confronta f nei vertici
%     4. direzioni (primo ordine, vale sempre): una direzione ammissibile
%        d con grad f . d < 0 (min) / > 0 (max) dice subito NO
%     5. se non ce ne sono, xbar e' LKKT (vincoli lineari = dominio regolare):
%        - problema convesso -> ottimo globale (LKKT sufficiente)
%        - altrimenti secondo ordine lungo le direzioni con grad f . d = 0
%          (f quadratica: phi(t) = f + (grad f . d) t + 1/2 d'Hd t^2 esatta)
%        - globale: confronto con i candidati (vertici, punti stazionari sui
%          lati, punto stazionario interno), esatto per f quadratica in 2D.
%   Restituisce R.ottimo ('SI' / 'NO' / 'LOCALE'), R.motivo.

if nargin < 6, opz = struct(); end
if ~isfield(opz, 'obiettivo'), opz.obiettivo = 'min'; end
mx = strcmpi(opz.obiettivo, 'max');
s = 1; if mx, s = -1; end          % lavoro sempre con un MIN di s*f
vars = vars(:).';
n = numel(vars);
A = ro_sym(A); b = ro_sym(b); b = b(:);
x = ro_sym(xbar); x = x(:);
m = size(A, 1);
gf = jacobian(f, vars).';
H = hessian(f, vars);
R = struct('ottimo', '?', 'motivo', '');

ro_stile('titolo', '\n================ %s e'' la soluzione ottima? (%s) ================\n', ro_sym2str(x.'), upper(opz.obiettivo));
fprintf('f(x) = %s, grad f = %s, H_f = %s\n', ro_sym2str(f), ro_sym2str(gf.'), ro_sym2str(H));

% ---------- 1. ammissibilita' ----------
ro_stile('passo', '\n--- 1. x e'' ammissibile? ---\n');
Ax = ro_mul(A, x);
att = [];
for i = 1:m
    r = double(Ax(i) - b(i));
    if r > 1e-12, st = 'VIOLATO'; elseif abs(r) <= 1e-12, st = 'attivo'; att(end+1) = i; else, st = 'non attivo'; end %#ok<AGROW>
    fprintf('   (%d)  %s . x = %s <= %s   %s\n', i, ro_sym2str(A(i, :)), ro_sym2str(Ax(i)), ro_sym2str(b(i)), st);
end
if any(double(Ax - b) > 1e-12)
    R = fine(R, 'NO', 'x non appartiene a P (vincolo violato).'); R.metodo = 'ammissibilita'''; return
end
fprintf('x e'' ammissibile. Vincoli attivi: %s\n', lista(att));
fx = simplify(subs(f, vars, x.'));
g = simplify(subs(gf, vars, x.'));
fprintf('f(x) = %s, grad f(x) = %s\n', ro_sym2str(fx), ro_sym2str(g.'));

% ---------- 2. convessita' ----------
ro_stile('passo', '\n--- 2. f e'' convessa o concava? ---\n');
quad = isempty(symvar(H));
conv = false; conc = false;
if quad
    ev = simplify(eig(H));
    evd = double(ev);
    conv = all(evd >= -1e-12); conc = all(evd <= 1e-12);
    fprintf('Autovalori di H_f: %s -> ', ro_sym2str(ev.'));
    if conv && conc, fprintf('f lineare (convessa e concava).\n');
    elseif conv, fprintf('f CONVESSA.\n');
    elseif conc, fprintf('f CONCAVA.\n');
    else, fprintf('f ne'' convessa ne'' concava (H indefinita).\n');
    end
else
    fprintf('f non quadratica: i passi sotto valgono solo in parte.\n');
end
probconv = (~mx && conv) || (mx && conc);     % problema convesso
vertici_ok = quad && ((~mx && conc) || (mx && conv));
if probconv
    fprintf('Problema convesso (%s di f %s su un poliedro): LKKT necessaria e sufficiente.\n', ...
        ternario(mx, 'max', 'min'), ternario(mx, 'concava', 'convessa'));
end

% vertici (servono al teorema dei vertici e al confronto globale)
[V, Vatt] = vertici(A, b, n, m);
limitato = n == 2 && ~isempty(V) && isempty(recessione(double(A)));

% ---------- 3. teorema dei vertici ----------
if vertici_ok && limitato
    ro_stile('passo', '\n--- 3. Teorema dei vertici (f %s, %s): ottimo in un vertice ---\n', ...
        ternario(mx, 'convessa', 'concava'), ternario(mx, 'MASSIMO', 'MINIMO'));
    fv = sym(zeros(size(V, 1), 1));
    righe = cell(size(V, 1), 3);
    for k = 1:size(V, 1)
        fv(k) = simplify(subs(f, vars, V(k, :)));
        righe(k, :) = {ro_sym2str(V(k, :)), Vatt{k}, ro_sym2str(fv(k))};
    end
    ro_tab({'Vertice', 'Vincoli attivi', 'f'}, righe);
    fvd = double(fv);
    if mx, [best, kb] = max(fvd); else, [best, kb] = min(fvd); end
    fprintf('Valore ottimo = %s nel vertice %s. f(x) = %s.\n', ro_sym2str(fv(kb)), ro_sym2str(V(kb, :)), ro_sym2str(fx));
    if abs(double(fx) - best) <= 1e-9 * max(1, abs(best))
        R = fine(R, 'SI', sprintf('teorema dei vertici: f(x) = %s e'' uguale al valore ottimo (%s globale).', ro_sym2str(fx), ternario(mx, 'massimo', 'minimo')));
    else
        R = fine(R, 'NO', sprintf('teorema dei vertici: il vertice %s ha f = %s, %s di f(x) = %s.', ro_sym2str(V(kb, :)), ro_sym2str(fv(kb)), ternario(mx, 'maggiore', 'minore'), ro_sym2str(fx)));
    end
    R.metodo = 'vertici';
    return
elseif vertici_ok
    fprintf('\n--- 3. Teorema dei vertici: NO (P illimitato o n ~= 2) ---\n');
else
    fprintf('\n--- 3. Teorema dei vertici: NO (serve f %s per il %s) ---\n', ...
        ternario(mx, 'convessa', 'concava'), ternario(mx, 'massimo', 'minimo'));
end

% ---------- 4. direzioni al primo ordine ----------
ro_stile('passo', '\n--- 4. Direzione ammissibile di %s? ---\n', ternario(mx, 'ASCESA', 'DISCESA'));
Ai = A(att, :);
if isempty(att)
    fprintf('Nessun vincolo attivo: ogni d e'' ammissibile.\n');
else
    for t = 1:numel(att)
        fprintf('   d ammissibile per (%d) se %s . d <= 0\n', att(t), ro_sym2str(A(att(t), :)));
    end
end
fprintf('Serve grad f(x) . d %s 0, grad f(x) = %s\n', ternario(mx, '>', '<'), ro_sym2str(g.'));
C = candidati(Ai, g, H, n);
dbest = []; vbest = 0;
Cd = double(C); gdn = double(g(:)); Aid = double(Ai);
for r = 1:size(C, 1)
    dn = Cd(r, :).';
    if ~isempty(att) && any(Aid * dn > 1e-12), continue; end
    v = s * (gdn.' * dn);
    if v < -1e-12 && (isempty(dbest) || norm(dn, 1) < norm(double(dbest), 1) - 1e-12)
        dbest = C(r, :).'; vbest = v; %#ok<NASGU>
    end
end
if ~isempty(dbest)
    d = dbest;
    gd = simplify(sum(g .* d));
    q = simplify(sum(d .* ro_mul(H, d)));
    tm = passo_max(A, b, x, d);
    fprintf('d = %s: ammissibile, grad f(x) . d = %s %s 0.\n', ro_sym2str(d.'), ro_sym2str(gd), ternario(mx, '>', '<'));
    if quad
        tt = sym('t');
        fprintf('phi(t) = f(x + t d) = %s  (t in [0, %s])\n', ro_sym2str(expand(fx + gd * tt + q * tt^2 / 2)), ro_sym2str(tm));
    end
    R = fine(R, 'NO', sprintf('d = %s ammissibile e di %s (grad f . d = %s): non e'' nemmeno %s locale.', ...
        ro_sym2str(d.'), ternario(mx, 'ascesa', 'discesa'), ro_sym2str(gd), ternario(mx, 'massimo', 'minimo')));
    R.metodo = 'direzioni';
    return
end
fprintf('Nessuna direzione ammissibile di %s: x e'' LKKT (vincoli lineari, Farkas).\n', ternario(mx, 'ascesa', 'discesa'));
lam = moltiplicatori(A, att, g, mx, m);
fprintf('Moltiplicatori: lambda = %s\n', ro_sym2str(lam.'));

% ---------- 5a. problema convesso ----------
if probconv
    ro_stile('passo', '\n--- 5. Problema convesso e x LKKT ---\n');
    R = fine(R, 'SI', sprintf('problema convesso e x LKKT (lambda = %s): %s globale.', ro_sym2str(lam.'), ternario(mx, 'massimo', 'minimo')));
    R.metodo = 'convesso';
    return
end

% ---------- 5b. secondo ordine ----------
ro_stile('passo', '\n--- 5. Secondo ordine (d ammissibili con grad f . d = 0) ---\n');
if ~quad
    fprintf('f non quadratica: decide il calcolo LKKT completo.\n');
    R = fine(R, '?', 'decidere con il calcolo LKKT completo.'); return
end
fprintf('phi(t) = f(x) + (grad f . d) t + (1/2) d''H d t^2 (esatto, f quadratica)\n');
dneg = []; trovate = 0;
Cd = double(C); gdn = double(g(:)); Aid = double(Ai);
for r = 1:size(C, 1)
    dn = Cd(r, :).';
    if ~isempty(att) && any(Aid * dn > 1e-12), continue; end
    if abs(gdn.' * dn) > 1e-12, continue; end
    d = C(r, :).';
    q = simplify(sum(d .* ro_mul(H, d)));
    trovate = trovate + 1;
    if trovate <= 6
        fprintf('   d = %s: d''H d = %s\n', ro_sym2str(d.'), ro_sym2str(q));
    end
    if double(s * q) < -1e-12 && isempty(dneg), dneg = d; end
end
if trovate == 0
    fprintf('   nessuna (cono critico = {0}).\n');
end
if ~isempty(dneg)
    q = simplify(sum(dneg .* ro_mul(H, dneg)));
    R = fine(R, 'NO', sprintf('d = %s ammissibile, grad f . d = 0, d''H d = %s %s 0: f %s lungo d, non e'' %s locale.', ...
        ro_sym2str(dneg.'), ro_sym2str(q), ternario(mx, '>', '<'), ternario(mx, 'sale', 'scende'), ternario(mx, 'massimo', 'minimo')));
    R.metodo = 'secondo ordine';
    return
end
fprintf('Nessuna direzione critica di %s: %s LOCALE.\n', ternario(mx, 'ascesa', 'discesa'), ternario(mx, 'massimo', 'minimo'));

% ---------- 6. globale: confronto con i candidati ----------
if ~limitato
    R = fine(R, 'LOCALE', sprintf('%s locale; P non limitato o n ~= 2: il globale non si decide qui.', ternario(mx, 'massimo', 'minimo')));
    return
end
ro_stile('passo', '\n--- 6. Globale: confronto con tutti i candidati (P compatto) ---\n');
fprintf('Candidati: vertici, stazionari sui lati, stazionario interno.\n');
[Pc, desc] = candidati_globali(f, vars, A, b, V, Vatt, gf);
fc = arrayfun(@(k) double(subs(f, vars, Pc(k, :))), 1:size(Pc, 1));
righe = cell(size(Pc, 1), 3);
for k = 1:size(Pc, 1)
    righe(k, :) = {ro_sym2str(Pc(k, :)), desc{k}, ro_sym2str(simplify(subs(f, vars, Pc(k, :))))};
end
ro_tab({'Candidato', 'tipo', 'f'}, righe);
if mx, [best, kb] = max(fc); else, [best, kb] = min(fc); end
if abs(double(fx) - best) <= 1e-9 * max(1, abs(best))
    R = fine(R, 'SI', sprintf('%s locale e f(x) = %s e'' il migliore tra i candidati: %s GLOBALE.', ...
        ternario(mx, 'massimo', 'minimo'), ro_sym2str(fx), ternario(mx, 'massimo', 'minimo')));
else
    R = fine(R, 'NO', sprintf('e'' solo %s locale: il candidato %s ha f = %s, %s di f(x) = %s.', ternario(mx, 'massimo', 'minimo'), ...
        ro_sym2str(Pc(kb, :)), ro_sym2str(simplify(subs(f, vars, Pc(kb, :)))), ternario(mx, 'maggiore', 'minore'), ro_sym2str(fx)));
end
R.metodo = 'candidati';
end

% =====================================================================
function R = fine(R, ott, motivo)
R.ottimo = ott; R.motivo = motivo;
ro_stile('risultato', '\n>>>>> RISPOSTA: %s <<<<<\n', ott);
ro_stile('risultato', '%s\n', motivo);
ro_risultati('riga', 'RISPOSTA: %s - %s', ott, motivo);
end

function C = candidati(Ai, g, H, n)
% direzioni da provare (n = 2): spigoli del cono ammissibile, normali dei
% vincoli attivi, +-gradiente, sua proiezione sui lati, autovettori di H,
% piccoli vettori interi.
C = sym(zeros(0, n));
if n ~= 2
    C = [sym(eye(n)); -sym(eye(n)); g.'; -g.'];
    return
end
for i = 1:size(Ai, 1)
    a = Ai(i, :);
    C = [C; [-a(2), a(1)]; [a(2), -a(1)]; -a; a]; %#ok<AGROW>
    t = [-a(2), a(1)];
    pr = simplify(sum(g(:).' .* t) * t);
    if any(double(pr) ~= 0), C = [C; -pr; pr]; end %#ok<AGROW>
end
if any(double(g) ~= 0)
    C = [C; -g.'; g.'; [-g(2), g(1)]; [g(2), -g(1)]];
end
[Ve, ~] = eig(H);
for k = 1:size(Ve, 2)
    v = simplify(Ve(:, k).');
    if ~isempty(symvar(v)), continue; end
    C = [C; v; -v]; %#ok<AGROW>
end
for a = -3:3
    for bb = -3:3
        if (a == 0 && bb == 0) || gcd(abs(a), abs(bb)) ~= 1, continue; end
        C = [C; sym([a bb])]; %#ok<AGROW>
    end
end
% scala in modo leggibile e togli i doppioni
D = sym(zeros(0, n));
Cd = double(C);                 % una sola conversione (le operazioni simboliche sono lente)
Dd = zeros(0, n);
for r = 1:size(C, 1)
    dv = Cd(r, :);
    if norm(dv) < 1e-12, continue; end
    k = find(abs(dv) > 1e-12, 1);
    dvs = dv / abs(dv(k));
    if ~isempty(Dd) && any(sqrt(sum((Dd - repmat(dvs, size(Dd, 1), 1)).^2, 2)) < 1e-9), continue; end
    D(end+1, :) = simplify(C(r, :) / abs(C(r, k))); %#ok<AGROW>
    Dd(end+1, :) = dvs; %#ok<AGROW>
end
C = D;
end

function t = passo_max(A, b, x, d)
Ad = double(ro_mul(A, d)); r = ro_mul(A, x);
t = sym(inf);
for i = 1:size(A, 1)
    if Ad(i) > 1e-12
        ti = simplify((b(i) - r(i)) / sum(A(i, :).' .* d));
        if double(ti) < double(t), t = ti; end
    end
end
end

function lam = moltiplicatori(A, att, g, mx, m)
% grad f + sum lambda_i A_i = 0 sui vincoli attivi (min: lambda >= 0; max: lambda <= 0)
lam = sym(zeros(m, 1));
if isempty(att), return; end
M = A(att, :).';
if rank(double(M)) == numel(att)
    sol = simplify((M.' * M) \ (M.' * (-g)));
else
    sol = simplify(pinv(double(M)) * double(-g));
    sol = ro_sym(round(sol * 1e9) / 1e9);
end
lam(att) = sol;
end

function [V, att] = vertici(A, b, n, m)
V = sym(zeros(0, n)); att = {};
if n ~= 2, return; end
Ad = double(A);
for i = 1:m
    for j = i + 1:m
        if rank(Ad([i j], :)) < 2, continue; end
        v = simplify(A([i j], :) \ b([i j]));
        if all(double(ro_mul(A, v) - b) <= 1e-9)
            dup = 0;
            for k = 1:size(V, 1)
                if norm(double(V(k, :)) - double(v.')) < 1e-9, dup = k; break; end
            end
            if dup
                att{dup} = [att{dup}, sprintf(', %d, %d', i, j)]; %#ok<AGROW>
            else
                V(end+1, :) = v.'; %#ok<AGROW>
                att{end+1} = sprintf('%d, %d', i, j); %#ok<AGROW>
            end
        end
    end
end
end

function r = recessione(A)
r = [];
for th = linspace(0, 2 * pi, 3601)
    v = [cos(th); sin(th)];
    if all(A * v <= 1e-12), r = v; return; end
end
end

function [P, desc] = candidati_globali(f, vars, A, b, V, Vatt, gf)
P = V; desc = cellfun(@(a) ['vertice (', a, ')'], Vatt, 'UniformOutput', false);
% lati: per ogni vincolo, i due vertici che vi stanno sopra
for i = 1:size(A, 1)
    on = find(abs(double(ro_mul(V, A(i, :).')) - double(b(i))) < 1e-9);
    if numel(on) < 2, continue; end
    v1 = V(on(1), :).'; v2 = V(on(end), :).';
    s_ = sym('s');
    phi = expand(subs(f, vars, (v1 + s_ * (v2 - v1)).'));
    dphi = diff(phi, s_);
    if isempty(symvar(dphi)), continue; end
    ss = solve(dphi == 0, s_);
    for k = 1:numel(ss)
        sv = double(ss(k));
        if isreal(sv) && sv > 1e-12 && sv < 1 - 1e-12
            P(end+1, :) = simplify(v1 + ss(k) * (v2 - v1)).'; %#ok<AGROW>
            desc{end+1} = sprintf('stazionario sul lato (%d)', i); %#ok<AGROW>
        end
    end
end
% punto stazionario interno
Hs = jacobian(gf, vars);
if abs(double(det(Hs))) > 1e-12
    xs = simplify(-(Hs \ subs(gf, vars, zeros(1, numel(vars)))));
    if all(double(ro_mul(A, xs) - b) < -1e-12)
        P(end+1, :) = xs.';
        desc{end+1} = 'stazionario interno (grad f = 0)';
    end
end
end

function s = lista(idx)
if isempty(idx), s = 'nessuno'; else, s = strjoin(arrayfun(@(i) sprintf('(%d)', i), idx, 'UniformOutput', false), ' '); end
end

function s = ternario(c, a, b)
if c, s = a; else, s = b; end
end
