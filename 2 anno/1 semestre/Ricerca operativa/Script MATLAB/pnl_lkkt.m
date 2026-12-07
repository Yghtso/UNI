function R = pnl_lkkt(f, g, h, vars, opz)
%PNL_LKKT  Esercizio "LKKT" del compito: regolarita', convessita',
%   moltiplicatori, classificazione dei punti (secondo ordine), massimi e
%   minimi globali, direzioni di ascesa/discesa.
%
%   R = pnl_lkkt(f, g, h, vars)
%   R = pnl_lkkt(f, g, h, vars, opz)
%
%   f    : funzione obiettivo simbolica, es. syms x1 x2; f = -x1 + 3*x2^2
%   g    : vettore dei vincoli g_i(x) <= 0 (simbolico), [] se nessuno
%   h    : vettore dei vincoli h_j(x) = 0 (simbolico), [] se nessuno
%   vars : [x1 x2]
%
%   opz.punti     : punti da classificare, una riga per punto (simbolici per
%                   avere valori esatti, es. [sym(1) 0; -sym(1)/6 sqrt(sym(143))/6]).
%                   Se manca o e' [], i punti LKKT vengono CALCOLATI risolvendo
%                   il sistema per ogni insieme di vincoli attivi.
%   opz.direzioni : punti (righe) dove cercare una direzione di ascesa e una
%                   di discesa ammissibili.
%   opz.compatto  : true/false se si sa che D e' compatto (se manca: test
%                   numerico in 2D).
%   opz.box       : [min max] per i controlli numerici (default [-10 10]).
%
%   Convenzioni: L = f + sum(lambda_i g_i) + sum(mu_j h_j), g <= 0.
%   Minimo: lambda >= 0. Massimo: lambda <= 0. Moltiplicatori discordi: sella.
%   Secondo ordine: H_xx L sul cono critico
%   {d : grad h d = 0, grad g_i d = 0 se lambda_i ~= 0, grad g_i d <= 0 se attivo con lambda_i = 0}.
%   Ogni conclusione viene confrontata con un controllo numerico (campionamento
%   di punti ammissibili vicini) come doppia verifica.

if nargin < 5, opz = struct(); end
if ~isfield(opz, 'punti'), opz.punti = []; end
if ~isfield(opz, 'direzioni'), opz.direzioni = []; end
if ~isfield(opz, 'box'), opz.box = [-10 10]; end
g = g(:); h = h(:);
vars = vars(:).';
n = numel(vars);
p = numel(g); q = numel(h);
if p == 0, g = sym(zeros(0, 1)); end
if q == 0, h = sym(zeros(0, 1)); end

ro_stile('titolo', '\n================ PNL: sistema LKKT ================\n');
fprintf('f(x) = %s\n', ro_sym2str(f));
for i = 1:p, fprintf('g%d(x) = %s <= 0\n', i, ro_sym2str(g(i))); end
for j = 1:q, fprintf('h%d(x) = %s = 0\n', j, ro_sym2str(h(j))); end

gf = jacobian(f, vars);
Hf = hessian(f, vars);
if p > 0, Jg = jacobian(g, vars); else, Jg = sym(zeros(0, n)); end
if q > 0, Jh = jacobian(h, vars); else, Jh = sym(zeros(0, n)); end
fprintf('\ngrad f = %s     H_f = %s\n', ro_sym2str(gf), ro_sym2str(Hf));
Hg = cell(1, p); Hh = cell(1, q);
for i = 1:p
    Hg{i} = hessian(g(i), vars);
    fprintf('grad g%d = %s     H_g%d = %s\n', i, ro_sym2str(Jg(i, :)), i, ro_sym2str(Hg{i}));
end
for j = 1:q
    Hh{j} = hessian(h(j), vars);
    fprintf('grad h%d = %s     H_h%d = %s\n', j, ro_sym2str(Jh(j, :)), j, ro_sym2str(Hh{j}));
end

% funzioni numeriche per i controlli
fn = fnum(f, vars);
gn = cell(1, p); hn = cell(1, q);
for i = 1:p, gn{i} = fnum(g(i), vars); end
for j = 1:q, hn{j} = fnum(h(j), vars); end

% ---------- convessita' ----------
ro_stile('passo', '\n--- Convessita'' ---\n');
[tf, sf] = tipo_hess(Hf, vars, opz.box);
fprintf('f: H_f %s  ->  %s\n', sf, conv_str(tf));
gconv = true(1, p); affine = true(1, p);
for i = 1:p
    [ti, si] = tipo_hess(Hg{i}, vars, opz.box);
    gconv(i) = ti >= 1 || ti == 3;
    affine(i) = ti == 3;
    fprintf('g%d: H %s  ->  %s\n', i, si, conv_str(ti));
end
haff = true(1, q);
for j = 1:q
    haff(j) = all(all(simplify(Hh{j}) == 0));
    if haff(j), fprintf('h%d: affine\n', j); else, fprintf('h%d: NON affine\n', j); end
end
Dconv = all(gconv) && all(haff);
if Dconv
    fprintf('D e'' CONVESSO (g convesse, h affini).\n');
else
    fprintf('D non e'' (garantito) convesso: ');
    if any(~gconv), fprintf('%s non convessa/e. ', strjoin(arrayfun(@(i) sprintf('g%d', i), find(~gconv), 'UniformOutput', false), ', ')); end
    if any(~haff), fprintf('vincoli di uguaglianza non affini.'); end
    fprintf('\n');
end
minconv = Dconv && (tf >= 1 || tf == 3);
maxconc = Dconv && (tf <= -1 || tf == 3);
fprintf('Min: %s convesso.  Max: %s concavo.\n', ...
    ternario(minconv, 'E''', 'NON e'''), ternario(maxconc, 'E''', 'NON e'''));
ro_risultati('riga', 'f %s;  D %s;  min %s convesso, max %s concavo', conv_str(tf), ternario(Dconv, 'convesso', 'non convesso'), ternario(minconv, 'E''', 'NON e'''), ternario(maxconc, 'E''', 'NON e'''));
if minconv, fprintf('  -> LKKT con lambda >= 0 = MIN GLOBALE.\n'); end
if maxconc, fprintf('  -> LKKT con lambda <= 0 = MAX GLOBALE.\n'); end

% ---------- regolarita' ----------
ro_stile('passo', '\n--- Regolarita'' del dominio ---\n');
tuttiaff = all(affine) && all(haff);
regolare_glob = false;
if tuttiaff
    fprintf('Vincoli lineari: dominio REGOLARE.\n');
    regolare_glob = true;
elseif all(gconv) && all(haff)
    xs = slater(gn, hn, n, opz.box);
    if ~isempty(xs) && q == 0
        fprintf('Slater: g%s < 0 (', vec2s(xs));
        fprintf('%s', strjoin(arrayfun(@(i) sprintf('g%d = %s', i, ro_num(round(gn{i}(xs) * 1e6) / 1e6)), 1:p, 'UniformOutput', false), ', '));
        fprintf('): dominio REGOLARE.\n');
        regolare_glob = true;
    else
        fprintf('Slater non verificata: controllo LICQ nei punti.\n');
    end
else
    fprintf('Vincoli non convessi: niente Slater, controllo LICQ nei punti.\n');
end
nonreg = punti_non_regolari(g, h, Jg, Jh, vars, gn, hn);
if ~isempty(nonreg)
    for k = 1:size(nonreg, 1)
        fprintf('PUNTO NON REGOLARE: %s (gradienti dei vincoli attivi linearmente dipendenti).\n', ro_sym2str(nonreg(k, :)));
    end
    regolare_glob = false;
elseif ~regolare_glob
    fprintf('Non ho trovato punti ammissibili in cui i gradienti dei vincoli attivi sono dipendenti:\n');
    fprintf('il dominio e'' REGOLARE (LICQ in ogni punto).\n');
    regolare_glob = true;
end
if regolare_glob
    ro_risultati('riga', 'Dominio REGOLARE');
else
    ro_risultati('riga', 'Dominio NON regolare in: %s', strjoin(arrayfun(@(k) ro_sym2str(nonreg(k, :)), 1:size(nonreg, 1), 'UniformOutput', false), ', '));
end

% ---------- punti ----------
P = opz.punti;
cercati = isempty(P);
if isempty(P)
    ro_stile('passo', '\n--- Ricerca dei punti LKKT (per ogni insieme di vincoli attivi) ---\n');
    P = trova_punti(f, g, h, gf, Jg, Jh, vars, gn, hn);
    if ~isempty(nonreg)
        P = unisci(P, nonreg);
    end
else
    if ~isa(P, 'sym'), P = ro_sym(P); end
end
np = size(P, 1);
fprintf('\nLagrangiana: L = f');
for i = 1:p, fprintf(' + lambda%d*g%d', i, i); end
for j = 1:q, fprintf(' + mu%d*h%d', j, j); end

info = cell(np, 1);
for k = 1:np
    info{k} = analizza(P(k, :), f, g, h, gf, Hf, Jg, Jh, Hg, Hh, vars, fn, gn, hn, p, q, n, affine, haff);
end

% ---------- globali ----------
ro_stile('passo', '\n--- Massimi e minimi globali ---\n');
if isfield(opz, 'compatto')
    comp = opz.compatto;
    fprintf('D compatto: %s (indicato in opz.compatto).\n', ternario(comp, 'SI', 'NO'));
else
    comp = compatto_num(gn, hn, n);
    if isempty(comp)
        fprintf('Compattezza di D non verificabile automaticamente (usa opz.compatto).\n');
        comp = false;
    elseif comp
        fprintf('D chiuso e limitato: COMPATTO.\n');
    else
        ro_stile('risultato', 'D NON e'' limitato (test numerico): niente Weierstrass.\n');
    end
end
vals = cellfun(@(s) s.fval, info);
okp = cellfun(@(s) s.amm, info);
if comp
    if regolare_glob
        fprintf('Weierstrass: max e min globali esistono e sono punti LKKT (confronto f).\n');
    else
        fprintf('Weierstrass: max e min globali tra i punti LKKT e quelli non regolari (confronto f).\n');
    end
end
[vmin, vmax, ymin, ymax] = campiona(fn, gn, hn, n, opz.box);
if bordo_ammissibile(gn, hn, n, opz.box)
    ro_stile('avviso', 'ATTENZIONE: D esce dal riquadro [%g, %g]^2 del controllo numerico: il controllo vede solo\nla parte di D dentro il riquadro. Se D e'' limitato allarga il riquadro (ES3.box) (i risultati teorici non cambiano).\n', opz.box(1), opz.box(2));
end
fmaxL = max(vals(okp)); fminL = min(vals(okp));
for k = 1:np
    s = info{k};
    if ~s.amm, continue; end
    tol = 1e-7 * max(1, abs(s.fval));
    % minimo globale
    if (minconv && s.cand_min) || (comp && abs(s.fval - fminL) < tol && (s.locmin || ~s.reg) && vmin >= s.fval - tol)
        s.minglob = true;
    elseif ~comp && ~(minconv && s.cand_min) && s.locmin
        s.minglob = vmin >= s.fval - tol;
        s.notaglob = 'verifica numerica';
    end
    if (maxconc && s.cand_max) || (comp && abs(s.fval - fmaxL) < tol && (s.locmax || ~s.reg) && vmax <= s.fval + tol)
        s.maxglob = true;
    elseif ~comp && ~(maxconc && s.cand_max) && s.locmax
        s.maxglob = vmax <= s.fval + tol;
        s.notaglob = 'verifica numerica';
    end
    if s.minglob, s.locmin = true; s.sella = false; end
    if s.maxglob, s.locmax = true; s.sella = false; end
    info{k} = s;
end
fprintf('Verifica su griglia in [%g, %g]^%d: min f ~ %.6g, max f ~ %.6g\n', opz.box(1), opz.box(2), n, vmin, vmax);
% la griglia sottostima gli estremi: se trova di meglio, mancano dei punti
if cercati && comp && any(okp)
    tolg = 1e-6 * max(1, max(abs([fminL, fmaxL])));
    if vmin < fminL - tolg
        ro_stile('avviso', 'ATTENZIONE: la ricerca automatica ha PERSO dei punti LKKT: f vale ~%.6g vicino a (%.4g, %.4g), meno del minimo\ndei punti trovati (%.6g). Il MINIMO globale non e'' in tabella: scrivi i punti in ES3.punti.\n', vmin, ymin(1), ymin(2), fminL);
    end
    if vmax > fmaxL + tolg
        ro_stile('avviso', 'ATTENZIONE: la ricerca automatica ha PERSO dei punti LKKT: f vale ~%.6g vicino a (%.4g, %.4g), piu'' del massimo\ndei punti trovati (%.6g). Il MASSIMO globale non e'' in tabella: scrivi i punti in ES3.punti.\n', vmax, ymax(1), ymax(2), fmaxL);
    end
end

% ---------- tabella ----------
ro_stile('titolo', '\n=== Tabella riassuntiva (come nel compito) ===\n');
intest = {'x', 'lambda', 'mu', 'f(x)', 'Max glob', 'Max loc', 'Min glob', 'Min loc', 'Sella'};
if q == 0, intest(3) = []; end
righe = {};
for k = 1:np
    s = info{k};
    if ~s.amm
        r = {ro_sym2str(P(k, :)), 'non ammissibile', '', '', '', '', '', '', ''};
    else
        r = {ro_sym2str(P(k, :)), s.lstr, s.mstr, ro_sym2str(s.f), sino(s.maxglob), sino(s.locmax), sino(s.minglob), sino(s.locmin), sino(s.sella)};
    end
    if q == 0, r(3) = []; end
    righe(end+1, :) = r; %#ok<AGROW>
end
ro_tab(intest, righe);
ro_risultati('tab', intest, righe);
for k = 1:np
    if ~isempty(info{k}.notaglob)
        fprintf('(%s: globale deciso con %s)\n', ro_sym2str(P(k, :)), info{k}.notaglob);
    end
end

% ---------- direzioni ----------
D = opz.direzioni;
if ~isempty(D)
    if ~isa(D, 'sym'), D = ro_sym(D); end
    for k = 1:size(D, 1)
        direzioni(D(k, :), f, g, h, gf, Jg, Jh, vars, fn, gn, hn, affine, haff, Hf, Hg, Hh);
    end
end
R = struct('punti', P, 'info', {info});
end

% =====================================================================
function F = fnum(e, vars)
Fh = matlabFunction(e, 'Vars', num2cell(vars));
switch numel(vars)
    case 1, F = @(x) Fh(x(1));
    case 2, F = @(x) Fh(x(1), x(2));
    otherwise, F = @(x) Fh(x(1), x(2), x(3));
end
end

function s = sino(t)
if t, s = 'SI'; else, s = 'NO'; end
end

function s = ternario(c, a, b)
if c, s = a; else, s = b; end
end

function s = vec2s(v)
s = ['(', strjoin(arrayfun(@(t) ro_num(t), v(:)', 'UniformOutput', false), ', '), ')'];
end

function s = conv_str(t)
switch t
    case 3, s = 'affine (convessa e concava)';
    case 2, s = 'strettamente convessa';
    case 1, s = 'convessa';
    case -1, s = 'concava';
    case -2, s = 'strettamente concava';
    otherwise, s = 'ne'' convessa ne'' concava';
end
end

function [t, s] = tipo_hess(H, vars, box)
% 3 = nulla, 2 = def pos, 1 = semidef pos, -1 = semidef neg, -2 = def neg, 0 = indefinita
H = simplify(H);
if all(all(H == 0))
    t = 3; s = 'nulla';
    return
end
if isempty(symvar(H))
    ev = eig(double(H));
    try
        evs = ro_sym2str(simplify(eig(H)));
    catch
        evs = vec2s(round(ev * 1e4) / 1e4);
    end
    s = sprintf('= %s costante, autovalori %s', ro_sym2str(H), evs);
    gr = false;
else
    % non costante: test su una griglia
    Fh = matlabFunction(H, 'Vars', num2cell(vars));
    pts = linspace(box(1), box(2), 9);
    ev = [];
    nn = numel(vars);
    if nn == 2
        for a = pts
            for b = pts
                ev = [ev; eig(Fh(a, b))]; %#ok<AGROW>
            end
        end
    else
        for a = pts
            ev = [ev; eig(Fh(a))]; %#ok<AGROW>
        end
    end
    s = sprintf('= %s non costante (autovalori su griglia in [%g,%g]: min %.4g, max %.4g)', ro_sym2str(H), box(1), box(2), min(ev), max(ev));
    gr = true;
end
tol = 1e-9;
if all(ev > tol), t = 2;
elseif all(ev > -tol), t = 1;
elseif all(ev < -tol), t = -2;
elseif all(ev < tol), t = -1;
else, t = 0;
end
if gr && abs(t) == 2, t = sign(t); end
end

function xs = slater(gn, hn, n, box)
xs = [];
if ~isempty(hn), return; end
cand = zeros(1, n);
pts = linspace(box(1), box(2), 21);
if n == 2
    [A, B] = meshgrid(pts, pts);
    cand = [cand; [A(:), B(:)]];
end
best = Inf;
for r = 1:size(cand, 1)
    vmax = -Inf;
    for i = 1:numel(gn)
        vmax = max(vmax, gn{i}(cand(r, :)));
    end
    if vmax < 0 && norm(cand(r, :)) < best
        xs = cand(r, :); best = norm(xs);
    end
end
end

function N = punti_non_regolari(g, h, Jg, Jh, vars, gn, hn)
% (solo n = 2) punti ammissibili con gradienti dei vincoli attivi dipendenti
N = sym(zeros(0, numel(vars)));
n = numel(vars);
if n ~= 2, return; end
cons = [g; h];
J = [Jg; Jh];
nc = numel(cons);
for i = 1:nc
    S = ro_solve([cons(i) == 0; J(i, 1) == 0; J(i, 2) == 0], vars);
    N = aggiungi_amm(N, S, gn, hn, vars);
end
for i = 1:nc
    for j = i + 1:nc
        d = simplify(J(i, 1) * J(j, 2) - J(i, 2) * J(j, 1));
        if isempty(symvar(d)) && double(d) == 0   % (senza isAlways: niente warning "Unable to prove")
            continue   % gradienti sempre paralleli (es. vincoli lineari paralleli)
        end
        S = ro_solve([cons(i) == 0; cons(j) == 0; d == 0], vars);
        N = aggiungi_amm(N, S, gn, hn, vars);
    end
end
end

function N = aggiungi_amm(N, S, gn, hn, ~)
for r = 1:size(S, 1)
    x = double(S(r, :));
    ok = true;
    for i = 1:numel(gn), ok = ok && gn{i}(x) <= 1e-9; end
    for j = 1:numel(hn), ok = ok && abs(hn{j}(x)) <= 1e-9; end
    if ok
        N = unisci(N, S(r, :));
    end
end
end

function P = unisci(P, Q)
for r = 1:size(Q, 1)
    dup = false;
    for k = 1:size(P, 1)
        if norm(double(P(k, :)) - double(Q(r, :))) < 1e-9, dup = true; break; end
    end
    if ~dup, P(end+1, :) = Q(r, :); end %#ok<AGROW>
end
end

function P = trova_punti(f, g, h, gf, Jg, Jh, vars, gn, hn)
n = numel(vars); p = numel(g); q = numel(h);
P = sym(zeros(0, n));
lam = sym(zeros(1, max(p, 1))); mu = sym(zeros(1, max(q, 1)));
for i = 1:max(p, 1), lam(i) = sym(sprintf('lambda%d', i)); end
for j = 1:max(q, 1), mu(j) = sym(sprintf('mu%d', j)); end
for mask = 0:2^p - 1
    S = find(bitget(mask, 1:p));
    eqs = gf.';
    for i = S, eqs = eqs + lam(i) * Jg(i, :).'; end
    for j = 1:q, eqs = eqs + mu(j) * Jh(j, :).'; end
    eqs = eqs == 0;
    for i = S, eqs = [eqs; g(i) == 0]; end %#ok<AGROW>
    for j = 1:q, eqs = [eqs; h(j) == 0]; end %#ok<AGROW>
    inc = vars;
    if ~isempty(S), inc = [inc, lam(S)]; end %#ok<AGROW>
    if q > 0, inc = [inc, mu(1:q)]; end %#ok<AGROW>
    sol = ro_solve(eqs, inc);
    nomeS = 'nessuno';
    if ~isempty(S), nomeS = strjoin(arrayfun(@(i) sprintf('g%d', i), S, 'UniformOutput', false), ', '); end
    trovati = {};
    for r = 1:size(sol, 1)
        x = sol(r, 1:n);
        xd = double(x); if all(abs(imag(xd(:))) < 1e-9), xd = real(xd); end
        ok = true;
        for i = 1:p, ok = ok && gn{i}(xd) <= 1e-9; end
        if ok
            P = unisci(P, x);
            trovati{end+1} = ro_sym2str(x); %#ok<AGROW>
        end
    end
    if isempty(trovati)
        fprintf('vincoli attivi {%s}: nessuna soluzione ammissibile\n', nomeS);
    else
        fprintf('vincoli attivi {%s}: %s\n', nomeS, strjoin(trovati, ', '));
    end
end
end

function s = analizza(x, f, g, h, gf, Hf, Jg, Jh, Hg, Hh, vars, fn, gn, hn, p, q, n, affine, haff)
s = struct('amm', true, 'fval', NaN, 'f', sym(0), 'lstr', '', 'mstr', '', 'cand_min', false, 'cand_max', false, ...
    'locmin', false, 'locmax', false, 'sella', false, 'minglob', false, 'maxglob', false, 'reg', true, 'notaglob', '');
xd = double(x); if all(abs(imag(xd(:))) < 1e-9), xd = real(xd); end
ro_stile('passo', '\n------ Punto x = %s ------\n', ro_sym2str(x));
gv = simplify(subs(g, vars, x)); hv = simplify(subs(h, vars, x));
for i = 1:p, fprintf('g%d(x) = %s', i, ro_sym2str(gv(i))); if i < p, fprintf(', '); end; end
if p > 0, fprintf('\n'); end
for j = 1:q, fprintf('h%d(x) = %s\n', j, ro_sym2str(hv(j))); end
gvd = double(gv); hvd = double(hv);
if any(gvd > 1e-9) || any(abs(hvd) > 1e-9)
    ro_stile('risultato', 'Il punto NON e'' ammissibile.\n');
    s.amm = false;
    return
end
att = find(abs(gvd) < 1e-9)';
s.f = simplify(subs(f, vars, x)); s.fval = double(s.f); if abs(imag(s.fval)) < 1e-9, s.fval = real(s.fval); end
fprintf('Vincoli attivi: %s.   f(x) = %s\n', lista(att, 'g'), ro_sym2str(s.f));
gfx = simplify(subs(gf, vars, x));
fprintf('grad f(x) = %s\n', ro_sym2str(gfx));
Ga = simplify(subs(Jg(att, :), vars, x));
Gh = simplify(subs(Jh, vars, x));
for t = 1:numel(att), fprintf('grad g%d(x) = %s\n', att(t), ro_sym2str(Ga(t, :))); end
for j = 1:q, fprintf('grad h%d(x) = %s\n', j, ro_sym2str(Gh(j, :))); end
A = [Ga; Gh].';           % n x (attivi + q)
nm = size(A, 2);
lam = sym(zeros(p, 1)); mu = sym(zeros(q, 1));
if nm == 0
    reg = true;
    fprintf('Nessun vincolo attivo: punto interno, regolare.\n');
    if any(abs(double(gfx)) > 1e-12)
        ro_stile('risultato', 'Punto interno con grad f(x) ~= 0: NON e'' LKKT.\n');
        s.lstr = 'nessuno (non LKKT)';
        num = locale_num(xd, fn, gn, hn, s.fval);
        fprintf('Controllo numerico: %s\n', num);
        return
    end
else
    rk = rank(double(A));
    lin = all(affine(att)) && all(haff);
    reg = rk == nm || lin;
    if rk == nm
        fprintf('Gradienti attivi indipendenti (rango %d): REGOLARE.\n', rk);
    elseif lin
        fprintf('Vincoli attivi lineari: REGOLARE.\n');
    else
        fprintf('Gradienti attivi DIPENDENTI (rango %d < %d): NON REGOLARE.\n', rk, nm);
    end
end
s.reg = reg;
rhs = -gfx.';
unico = true;
if nm > 0
    % sistema grad f + A * [lambda_att; mu] = 0
    fprintf('Sistema: grad f(x) + ');
    nomi = [arrayfun(@(i) sprintf('lambda%d', i), att, 'UniformOutput', false), arrayfun(@(j) sprintf('mu%d', j), 1:q, 'UniformOutput', false)];
    fprintf('%s = 0\n', strjoin(cellfun(@(nm_, k) sprintf('%s*%s', nm_, ro_sym2str(A(:, k).')), nomi, num2cell(1:nm), 'UniformOutput', false), ' + '));
    for r = 1:n
        fprintf('   %s', ro_sym2str(gfx(r)));
        for k = 1:nm
            fprintf(' + (%s)*%s', ro_sym2str(A(r, k)), nomi{k});
        end
        fprintf(' = 0\n');
    end
    Ad = double(A); rd = double(rhs);
    if rank(Ad) == nm
        % righe indipendenti -> soluzione esatta
        [~, ~, E] = qr(Ad.', 0);
        righe = sort(E(1:nm));
        sol = simplify(A(righe, :) \ rhs(righe));
        res = simplify(A * sol - rhs);
        if any(abs(double(res)) > 1e-9)
            ro_stile('risultato', 'Sistema senza soluzione: NON e'' LKKT.\n');
            s.lstr = 'nessuno (non LKKT)';
            s.mstr = '';
            s.sella = false;
            return
        end
    else
        % non regolare: soluzione non unica
        unico = false;
        lp = pinv(Ad) * rd;
        if norm(Ad * lp - rd) > 1e-7
            fprintf('Sistema senza soluzione: NON e'' LKKT (ma non regolare: puo'' essere un estremo, vedi verifica numerica).\n');
            s.lstr = 'nessuno';
        else
            N = null(Ad);
            fprintf('Infinite soluzioni: [%s] = %s + t*%s, t reale.\n', strjoin(nomi, ', '), vec2s(round(lp * 1e6) / 1e6), vec2s(round(N(:, 1) / max(abs(N(:, 1))) * 1e6) / 1e6));
            fprintf('Moltiplicatori NON unici: il segno non classifica.\n');
            s.lstr = 'non unici';
        end
        sol = [];
    end
    if ~isempty(sol)
        for t = 1:numel(att), lam(att(t)) = sol(t); end
        for j = 1:q, mu(j) = sol(numel(att) + j); end
    end
end
if unico && ~strcmp(s.lstr, 'nessuno (non LKKT)')
    s.lstr = ro_sym2str(lam.');
    if p == 1, s.lstr = ro_sym2str(lam(1)); end
    if p == 0, s.lstr = '-'; end
    s.mstr = ro_sym2str(mu.');
    if q == 1, s.mstr = ro_sym2str(mu(1)); end
    fprintf('Moltiplicatori: lambda = %s', s.lstr);
    if q > 0, fprintf(', mu = %s', s.mstr); end
    fprintf('\n');
end

% ---- segni ----
cand = '';
if unico
    if isempty(att), ld = []; else, ld = double(lam(att)); end
    if isempty(ld) || all(abs(ld) < 1e-12)
        cand = 'entrambi';
        fprintf('lambda = 0: candidato min e max.\n');
    elseif all(ld > -1e-12)
        cand = 'min';
        fprintf('lambda >= 0: candidato MIN.\n');
    elseif all(ld < 1e-12)
        cand = 'max';
        fprintf('lambda <= 0: candidato MAX.\n');
    else
        cand = 'sella';
        fprintf('lambda discordi: SELLA.\n');
    end
end
s.cand_min = any(strcmp(cand, {'min', 'entrambi'}));
s.cand_max = any(strcmp(cand, {'max', 'entrambi'}));

% ---- secondo ordine ----
teo = '';
if unico && ~strcmp(cand, 'sella')
    HL = subs(Hf, vars, x);
    for t = att(:)', HL = HL + lam(t) * subs(Hg{t}, vars, x); end
    for j = 1:q, HL = HL + mu(j) * subs(Hh{j}, vars, x); end
    HL = simplify(HL);
    fprintf('H_xx L(x) = %s\n', ro_sym2str(HL));
    forti = att(abs(ld) > 1e-12);
    deboli = att(abs(ld) <= 1e-12);
    S = [simplify(subs(Jg(forti, :), vars, x)); Gh];
    W = simplify(subs(Jg(deboli, :), vars, x));
    if isempty(S)
        Z = sym(eye(n));
        fprintf('Cono critico: tutte le d (nessun lambda ~= 0)');
    else
        Z = nullsym(S, n);
        fprintf('Cono critico: {d : %s}', strjoin(arrayfun(@(r) sprintf('%s . d = 0', ro_sym2str(S(r, :))), 1:size(S, 1), 'UniformOutput', false), ', '));
    end
    if ~isempty(W)
        fprintf(' con in piu'' %s', strjoin(arrayfun(@(r) sprintf('%s . d <= 0', ro_sym2str(W(r, :))), 1:size(W, 1), 'UniformOutput', false), ', '));
    end
    fprintf('\n');
    [qmin, qmax, desc] = forma_sul_cono(HL, Z, W);
    fprintf('%s\n', desc);
    teo = decidi(cand, qmin, qmax);
    fprintf('Secondo ordine -> %s\n', teo);
elseif strcmp(cand, 'sella')
    teo = 'sella';
end

% ---- controllo numerico ----
num = locale_num(xd, fn, gn, hn, s.fval);
fprintf('Verifica numerica: %s\n', num);
if isempty(teo) || strcmp(teo, 'dubbio')
    fin = num;
    if ~reg, fprintf('(non regolare: decide la verifica numerica)\n'); end
else
    fin = teo;
    if ~strcmp(teo, num)
        ro_stile('avviso', 'ATTENZIONE: la teoria dice "%s" ma il controllo numerico dice "%s": ricontrollare.\n', teo, num);
    end
end
switch fin
    case 'min locale', s.locmin = true;
    case 'max locale', s.locmax = true;
    case 'sella', s.sella = true;
    case 'costante', s.locmin = true; s.locmax = true;
end
ro_stile('risultato', '=> %s\n', upper(fin));
end

function Z = nullsym(S, n)
Sd = double(S);
r = rank(Sd);
if r >= n
    Z = sym(zeros(n, 0));
    return
end
if n == 2 && r == 1
    [~, k] = max(sum(abs(Sd), 2));
    Z = [-S(k, 2); S(k, 1)];
    Zd = double(Z);
    j = find(abs(Zd) > 1e-12, 1, 'last');
    Z = simplify(Z / Z(j));     % direzione "semplice": ultima componente = 1
    return
end
try
    Z = null(S);
    if isempty(Z), Z = ro_sym(null(Sd)); end
catch
    Z = ro_sym(null(Sd));
end
end

function [qmin, qmax, desc] = forma_sul_cono(HL, Z, W)
k = size(Z, 2);
if k == 0
    qmin = Inf; qmax = -Inf;
    desc = 'Il cono critico e'' {0}: la condizione sufficiente del secondo ordine e'' soddisfatta.';
    return
end
Q = sym(zeros(k));
for i = 1:k
    for j = 1:k
        Q(i, j) = simplify(sum(Z(:, i) .* (HL * Z(:, j))));
    end
end
Qd = double(Q);
if k == 1
    Wz = double(W * Z);
    pos = all(Wz <= 1e-12); neg = all(-Wz <= 1e-12);
    desc = sprintf('d = s*%s, d''*H_xx L*d = %s*s^2', ro_sym2str(Z.'), ro_sym2str(Q));
    if ~pos && ~neg
        qmin = Inf; qmax = -Inf;
        desc = [desc, '  ma il cono contiene solo d = 0.'];
        return
    end
    if ~(pos && neg)
        desc = [desc, sprintf('  (solo s %s 0 per i vincoli con lambda = 0)', ternario(pos, '>=', '<='))];
    end
    qmin = Qd; qmax = Qd;
    return
end
if isempty(W)
    ev = eig(Qd);
    qmin = min(ev); qmax = max(ev);
    if k == 2 && isequal(double(Z), eye(2))
        desc = sprintf('d''*H_xx L*d con d qualsiasi: autovalori di H_xx L = %s', vec2s(round(ev * 1e6) / 1e6));
    else
        desc = sprintf('Z''*H_xx L*Z = %s, autovalori %s', ro_sym2str(Q), vec2s(round(ev * 1e6) / 1e6));
    end
else
    th = linspace(0, 2 * pi, 3601);
    Wz = double(W * Z);
    vals = [];
    for t = th
        w = [cos(t); sin(t)];
        if all(Wz * w <= 1e-12)
            vals(end+1) = w' * Qd * w; %#ok<AGROW>
        end
    end
    qmin = min(vals); qmax = max(vals);
    desc = sprintf('Z''*H_xx L*Z = %s ristretta al cono: valori tra %.4g e %.4g', ro_sym2str(Q), qmin, qmax);
end
end

function t = decidi(cand, qmin, qmax)
tol = 1e-12;
switch cand
    case 'min'
        if qmin > tol, t = 'min locale';
        elseif qmin < -tol, t = 'sella';
        else, t = 'dubbio';
        end
    case 'max'
        if qmax < -tol, t = 'max locale';
        elseif qmax > tol, t = 'sella';
        else, t = 'dubbio';
        end
    otherwise
        if qmin > tol, t = 'min locale';
        elseif qmax < -tol, t = 'max locale';
        elseif qmin < -tol && qmax > tol, t = 'sella';
        else, t = 'dubbio';
        end
end
end

function t = locale_num(x, fn, gn, hn, fx)
n = numel(x);
ok = true(1, 0); d = [];
rr = [1e-2, 3e-3, 1e-3, 3e-4];
if n == 2
    if isempty(hn), nd = 1441; else, nd = 361; end   % con vincoli di uguaglianza ogni punto va proiettato sul vincolo
    th = linspace(0, 2 * pi, nd); th(end) = [];
    dirs = [cos(th); sin(th)];
else
    dirs = [1, -1];
end
for r = rr
    for k = 1:size(dirs, 2)
        y = x(:) + r * dirs(:, k);
        if ~isempty(hn)
            y = proietta(y, hn);
            if isempty(y), continue; end
        end
        amm = true;
        for i = 1:numel(gn), amm = amm && gn{i}(y) <= 1e-12; end
        if ~amm, continue; end
        d(end+1) = fn(y) - fx; %#ok<AGROW>
    end
end
% punti sul bordo: ci si muove lungo ogni vincolo attivo e si torna sul vincolo
if n == 2
    for i = 1:numel(gn)
        if abs(gn{i}(x(:))) > 1e-9, continue; end
        for r = rr
            for sg = [-1, 1]
                gr = ngrad(gn{i}, x(:));
                if norm(gr) < 1e-12, continue; end
                y = x(:) + sg * r * [-gr(2); gr(1)] / norm(gr);
                for itn = 1:40
                    gr = ngrad(gn{i}, y);
                    y = y - gn{i}(y) * gr / (gr' * gr);
                end
                if ~isempty(hn)
                    y = proietta(y, hn);
                    if isempty(y), continue; end
                end
                amm = true;
                for j = 1:numel(gn), amm = amm && gn{j}(y) <= 1e-12; end
                if amm, d(end+1) = fn(y) - fx; end %#ok<AGROW>
            end
        end
    end
end
tol = 1e-11 * max(1, abs(fx));
if isempty(d)
    t = 'punto isolato';
elseif all(abs(d) <= tol)
    t = 'costante';
elseif all(d >= -tol)
    t = 'min locale';
elseif all(d <= tol)
    t = 'max locale';
else
    t = 'sella';
end
end

function gr = ngrad(F, y)
gr = zeros(numel(y), 1);
for k = 1:numel(y)
    e = zeros(numel(y), 1); e(k) = 1e-7;
    gr(k) = (F(y + e) - F(y - e)) / 2e-7;
end
end

function y = proietta(y, hn)
for it = 1:30
    hv = cellfun(@(hh) hh(y), hn);
    if norm(hv) < 1e-13, return; end
    J = zeros(numel(hn), numel(y));
    for j = 1:numel(hn)
        for k = 1:numel(y)
            e = zeros(size(y)); e(k) = 1e-7;
            J(j, k) = (hn{j}(y + e) - hn{j}(y - e)) / 2e-7;
        end
    end
    y = y - pinv(J) * hv(:);
end
if norm(cellfun(@(hh) hh(y), hn)) > 1e-10, y = []; end
end

function c = compatto_num(gn, hn, n)
c = [];
if n ~= 2 || ~isempty(hn), return; end
c = true;
th = linspace(0, 2 * pi, 721);
for R = [1e2, 1e3, 1e4]
    for t = th
        y = R * [cos(t); sin(t)];
        amm = true;
        for i = 1:numel(gn), amm = amm && gn{i}(y) <= 0; end
        if amm, c = false; return; end
    end
end
end

function [vmin, vmax, ymin, ymax] = campiona(fn, gn, hn, n, box)
vmin = Inf; vmax = -Inf; ymin = [NaN; NaN]; ymax = [NaN; NaN];
if n ~= 2, return; end
if isempty(hn), npt = 401; else, npt = 101; end   % con uguaglianze ogni punto della griglia va proiettato sul vincolo
pts = linspace(box(1), box(2), npt);
for a = pts
    for b = pts
        y = [a; b];
        if ~isempty(hn)
            y = proietta(y, hn);
            if isempty(y), continue; end
        end
        amm = true;
        for i = 1:numel(gn), amm = amm && gn{i}(y) <= 1e-12; end
        if amm
            v = fn(y);
            if v < vmin, vmin = v; ymin = y; end
            if v > vmax, vmax = v; ymax = y; end
        end
    end
end
end

function b = bordo_ammissibile(gn, hn, n, box)
% true se sul bordo del riquadro box ci sono punti di D (solo n = 2, senza uguaglianze)
b = false;
if n ~= 2 || ~isempty(hn), return; end
t = linspace(box(1), box(2), 401);
P = [t', box(1) * ones(401, 1); t', box(2) * ones(401, 1); box(1) * ones(401, 1), t'; box(2) * ones(401, 1), t'];
for r = 1:size(P, 1)
    amm = true;
    for i = 1:numel(gn), amm = amm && gn{i}(P(r, :)') <= 0; end
    if amm, b = true; return; end
end
end

function s = lista(idx, pre)
if isempty(idx)
    s = 'nessuno';
else
    s = strjoin(arrayfun(@(i) sprintf('%s%d', pre, i), idx, 'UniformOutput', false), ', ');
end
end

% ---------------------------------------------------------------------
function direzioni(x, f, g, h, gf, Jg, Jh, vars, fn, gn, hn, affine, haff, Hf, Hg, Hh)
n = numel(vars);
xd = double(x); if all(abs(imag(xd(:))) < 1e-9), xd = real(xd); end
ro_stile('passo', '\n--- Direzioni di ascesa e discesa in x = %s ---\n', ro_sym2str(x));
ro_risultati('riga', 'Direzioni in %s (grad f = %s):', ro_sym2str(x), ro_sym2str(simplify(subs(gf, vars, x)).'));
gv = double(subs(g, vars, x));
att = find(abs(gv) < 1e-9)';
gfx = simplify(subs(gf, vars, x));
fprintf('grad f(x) = %s\n', ro_sym2str(gfx));
Ga = simplify(subs(Jg(att, :), vars, x));
for t = 1:numel(att)
    if affine(att(t))
        fprintf('g%d attivo (lineare): d ammissibile se %s . d <= 0\n', att(t), ro_sym2str(Ga(t, :)));
    else
        fprintf('g%d attivo: d ammissibile (retta) se %s . d < 0\n', att(t), ro_sym2str(Ga(t, :)));
    end
end
if ~isempty(h)
    Gh = simplify(subs(Jh, vars, x));
    for j = 1:numel(h)
        fprintf('Vincolo h%d: serve %s . d = 0', j, ro_sym2str(Gh(j, :)));
        if ~haff(j), fprintf(' (h non lineare: solo lungo la curva)'); end
        fprintf('\n');
    end
end
% candidati: vettori interi piccoli
cand = [];
for a = -3:3
    for b = -3:3
        if (a == 0 && b == 0) || gcd(abs(a), abs(b)) ~= 1, continue; end
        cand(end+1, :) = [a b]; %#ok<AGROW>
    end
end
[~, o] = sort(sum(abs(cand), 2) + 0.01 * (cand(:, 1) < 0) + 0.001 * (cand(:, 2) < 0));
cand = cand(o, :);
gfd = double(gfx);
asc = []; dis = [];
for r = 1:size(cand, 1)
    d = cand(r, :)';
    if ~amm_dir(xd(:), d, gn, hn), continue; end
    v = gfd * d;
    if v > 1e-12 && isempty(asc), asc = d; end
    if v < -1e-12 && isempty(dis), dis = d; end
end
fprintf('Primo ordine (segno di grad f . d):\n');
riporta('ascesa', asc, gfd, xd, fn);
riporta('discesa', dis, gfd, xd, fn);
if ~isempty(asc) && ~isempty(dis), return; end
if n ~= 2, return; end

% ---- secondo ordine: direzioni con grad f . d = 0 ----
% (a) rettilinee ammissibili con grad f . d = 0: phi''(0) = d' H_f d
% (b) lungo il bordo di un vincolo attivo NON lineare (curva g_i = 0 o h_j = 0):
%     d = tangente; se grad f . d = 0 allora grad f = -lambda grad g_i e
%     phi''(0) = d' (H_f + lambda H_gi) d   (restrizione di f al bordo)
ro_stile('passo', 'Secondo ordine (d con grad f . d = 0):\n');
HfS = simplify(subs(Hf, vars, x)); Hfx = double(HfS);
trov = struct('asc', false, 'dis', false);
% (a) rettilinee
for r = 1:size(cand, 1)
    d = cand(r, :)';
    if abs(gfd * d) > 1e-12 || ~amm_dir(xd(:), d, gn, hn), continue; end
    q2 = d' * Hfx * d;
    tipo = segno2(q2);
    if isempty(tipo) || trov.(tipo), continue; end
    if (strcmp(tipo, 'asc') && ~isempty(asc)) || (strcmp(tipo, 'dis') && ~isempty(dis)), continue; end
    trov.(tipo) = true;
    fprintf('d = %s: grad f . d = 0, phi''''(0) = d'' H_f d = %s %s 0\n', vec2s(d), ro_num(round(q2 * 1e9) / 1e9), ternario(q2 > 0, '>', '<'));
    ro_stile('risultato', '=> %s (secondo ordine): d = %s   [f(x + 0.001 d) - f(x) = %.3g]\n', nome(tipo), vec2s(d), fn(xd(:) + 1e-3 * d) - fn(xd(:)));
    ro_risultati('riga', '   %s: d = %s  (grad f . d = 0, d''H_f d = %s)', lower(nome(tipo)), vec2s(d), ro_num(round(q2 * 1e9) / 1e9));
end
% (b) lungo il bordo dei vincoli attivi non lineari
vinc = {}; % {nome, grad simbolico, hessiana, funzione numerica, tipo}
for t = 1:numel(att)
    i = att(t);
    if affine(i), continue; end
    vinc(end+1, :) = {sprintf('g%d', i), simplify(subs(Jg(i, :), vars, x)), simplify(subs(Hg{i}, vars, x)), gn{i}, 'g'}; %#ok<AGROW>
end
for j = 1:numel(h)
    if haff(j), continue; end
    vinc(end+1, :) = {sprintf('h%d', j), simplify(subs(Jh(j, :), vars, x)), simplify(subs(Hh{j}, vars, x)), hn{j}, 'h'}; %#ok<AGROW>
end
for r = 1:size(vinc, 1)
    G = vinc{r, 2}; Gd = double(G);
    if norm(Gd) < 1e-12, continue; end
    tg = [-G(2), G(1)];                       % tangente al bordo
    tg = semplice(tg);                        % scalata: es. (0, 1), (1, sqrt(3))
    for sg = [1, -1]
        d = sg * tg(:); dd = double(d);
        % gli ALTRI vincoli attivi devono restare soddisfatti lungo la curva
        ok = true;
        for t = 1:numel(att)
            if strcmp(vinc{r, 1}, sprintf('g%d', att(t))), continue; end
            if double(Ga(t, :)) * dd > 1e-12, ok = false; end
        end
        for jj = 1:numel(h)
            if ~strcmp(vinc{r, 1}, sprintf('h%d', jj)), ok = false; end
        end
        if ~ok, continue; end
        v1 = simplify(sum(gfx(:) .* d(:)));
        if abs(double(v1)) > 1e-12
            tipo = segno2(double(v1)); q2 = []; lam = [];
        else
            lam = simplify(-sum(gfx(:) .* G(:)) / sum(G(:) .* G(:)));
            Hl = HfS + lam * vinc{r, 3};
            q2s = simplify(sum(d(:) .* ro_mul(Hl, d(:))));
            q2 = double(q2s);
            tipo = segno2(q2);
        end
        if isempty(tipo) || trov.(tipo), continue; end
        if (strcmp(tipo, 'asc') && ~isempty(asc)) || (strcmp(tipo, 'dis') && ~isempty(dis)), continue; end
        % controllo numerico: ci si muove lungo il bordo (proiezione di Newton sulla curva)
        y = curva(xd(:), dd / norm(dd), 1e-3, vinc{r, 4});
        amm = true;
        for i = 1:numel(gn), amm = amm && gn{i}(y) <= 1e-10; end
        for jj = 1:numel(hn), amm = amm && abs(hn{jj}(y)) <= 1e-10; end
        if ~amm, continue; end
        trov.(tipo) = true;
        fprintf('Bordo %s = 0: tangente d = %s (grad %s . d = 0)', vinc{r, 1}, ro_sym2str(d.'), vinc{r, 1});
        if isempty(q2)
            fprintf(', grad f . d = %s %s 0\n', ro_sym2str(v1), ternario(double(v1) > 0, '>', '<'));
        else
            fprintf(', grad f . d = 0\n');
            fprintf('   grad f = -lambda grad %s con lambda = %s;  phi''''(0) = d'' (H_f + lambda H_%s) d = %s %s 0\n', ...
                vinc{r, 1}, ro_sym2str(lam), vinc{r, 1}, ro_sym2str(q2s), ternario(q2 > 0, '>', '<'));
            fprintf('   H_f + lambda H_%s = %s\n', vinc{r, 1}, ro_sym2str(Hl));
            fprintf('   f lungo il bordo: parabola %s\n', ternario(q2 > 0, 'verso l''alto', 'verso il basso'));
        end
        if isempty(q2), anche = ''; else, anche = ' (anche -d)'; end
        ro_stile('risultato', '=> %s lungo il bordo: d = %s%s   [f(x(0.001)) - f(x) = %.3g]\n', nome(tipo), ro_sym2str(d.'), anche, fn(y) - fn(xd(:)));
        if isempty(q2)
            ro_risultati('riga', '   %s lungo il bordo %s = 0: tangente d = %s (grad f . d = %s)', lower(nome(tipo)), vinc{r, 1}, ro_sym2str(d.'), ro_sym2str(v1));
        else
            ro_risultati('riga', '   %s lungo il bordo %s = 0: tangente d = %s, lambda = %s, phi''''(0) = %s', lower(nome(tipo)), vinc{r, 1}, ro_sym2str(d.'), ro_sym2str(lam), ro_sym2str(q2s));
        end
    end
end
if isempty(asc) && ~trov.asc
    ro_stile('risultato', 'Ascesa: NON ESISTE (nemmeno al secondo ordine).\n');
    ro_risultati('riga', '   ascesa: NON ESISTE');
end
if isempty(dis) && ~trov.dis
    ro_stile('risultato', 'Discesa: NON ESISTE (nemmeno al secondo ordine).\n');
    ro_risultati('riga', '   discesa: NON ESISTE');
end
end

function d = semplice(d)
% scala la tangente in modo leggibile: (0, +-1), (+-1, 0) oppure prima componente +-1
dv = double(d);
if abs(dv(1)) < 1e-12
    d = d / abs(d(2));
else
    d = simplify(d / abs(d(1)));
end
end

function t = segno2(v)
if v > 1e-12, t = 'asc'; elseif v < -1e-12, t = 'dis'; else, t = ''; end
end

function s = nome(t)
if strcmp(t, 'asc'), s = 'ASCESA'; else, s = 'DISCESA'; end
end

function y = curva(x, d, e, G)
% punto sulla curva G = 0 a distanza ~e da x nella direzione tangente d
y = x + e * d;
for it = 1:50
    gr = zeros(2, 1);
    for k = 1:2
        ek = zeros(2, 1); ek(k) = 1e-8;
        gr(k) = (G(y + ek) - G(y - ek)) / 2e-8;
    end
    y = y - G(y) * gr / (gr' * gr);
end
end

function ok = amm_dir(x, d, gn, hn)
ok = true;
for e = [1e-3, 1e-5, 1e-7]
    y = x + e * d;
    for i = 1:numel(gn), ok = ok && gn{i}(y) <= 1e-14; end
    for j = 1:numel(hn), ok = ok && abs(hn{j}(y)) <= 1e-12; end
end
end

function riporta(tipo, d, gfd, x, fn)
if isempty(d)
    fprintf('%s: nessuna d rettilinea ammissibile con grad f . d %s 0\n', ...
        tipo, ternario(strcmp(tipo, 'ascesa'), '>', '<'));
else
    ro_stile('risultato', '%s: d = %s, grad f . d = %s %s 0   [f(x + 0.001 d) - f(x) = %.3g]\n', tipo, vec2s(d), ro_num(round(gfd * d * 1e9) / 1e9), ternario(gfd * d > 0, '>', '<'), fn(x(:) + 1e-3 * d) - fn(x(:)));
    ro_risultati('riga', '   %s: d = %s  (grad f . d = %s)', tipo, vec2s(d), ro_num(round(gfd * d * 1e9) / 1e9));
end
end
