function R = pnl_frank_wolfe(f, vars, A, b, x0, npassi, opz)
%PNL_FRANK_WOLFE  Metodo di Frank-Wolfe su un poliedro limitato P = {x : A x <= b}.
%
%   R = pnl_frank_wolfe(f, vars, A, b, x0)            1 passo, minimo
%   R = pnl_frank_wolfe(f, vars, A, b, x0, npassi)
%   R = pnl_frank_wolfe(f, vars, A, b, x0, npassi, opz)
%
%   opz.obiettivo : 'min' (default) oppure 'max'
%
%   Per ogni passo: problema linearizzato min (o max) grad f(x)' y su P,
%   risolto confrontando i vertici di P (calcolati tutti, con i vincoli
%   attivi); direzione d = y - x; stop se grad f(x)' d >= 0 (min) / <= 0 (max);
%   passo t in [0,1] che ottimizza phi(t) = f(x + t d).

if nargin < 6 || isempty(npassi), npassi = 1; end
if nargin < 7, opz = struct(); end
if ~isfield(opz, 'obiettivo'), opz.obiettivo = 'min'; end
mx = strcmpi(opz.obiettivo, 'max');
vars = vars(:).';
A = ro_sym(A); b = ro_sym(b); b = b(:);
x = ro_sym(x0); x = x(:);
n = numel(vars); m = size(A, 1);
gf = jacobian(f, vars).';
t = sym('t');

ro_stile('titolo', '\n================ FRANK-WOLFE (%s) ================\n', upper(opz.obiettivo));
fprintf('f(x) = %s, grad f = %s\n', ro_sym2str(f), ro_sym2str(gf.'));
[V, att] = vertici(A, b, n, m);
fprintf('Vertici di P:\n');
for k = 1:size(V, 1)
    fprintf('   %s  (vincoli attivi %s)\n', ro_sym2str(V(k, :)), att{k});
end
illim = recessione(double(A), n);

righe = {};
for it = 1:npassi
    fx = simplify(subs(f, vars, x.'));
    g = simplify(subs(gf, vars, x.'));
    ro_stile('passo', '\n--- Passo %d: x = %s, f(x) = %s, grad f(x) = %s ---\n', it, ro_sym2str(x.'), ro_sym2str(fx), ro_sym2str(g.'));
    lin = simplify(sum(g .* vars.'));
    fprintf('Linearizzato: %s %s su P (vertici)\n', ternario(mx, 'max', 'min'), ro_sym2str(lin));
    if ~isempty(illim)
        gd = double(g).' * illim;
        if (mx && gd > 1e-12) || (~mx && gd < -1e-12)
            ro_stile('avviso', 'ATTENZIONE: P non e'' limitato e il linearizzato e'' illimitato lungo %s.\n', mat2str(round(illim' * 1e4) / 1e4));
        end
    end
    vals = sym(zeros(size(V, 1), 1));
    for k = 1:size(V, 1)
        vals(k) = simplify(sum(g .* V(k, :).'));
        fprintf('   vertice %s: %s\n', ro_sym2str(V(k, :)), ro_sym2str(vals(k)));
    end
    vd = double(vals);
    if mx, best = max(vd); else, best = min(vd); end
    kk = find(abs(vd - best) < 1e-9);
    y = V(kk(1), :).';
    if numel(kk) > 1
        fprintf('PARITA'' tra i vertici %s (lato ottimo per il linearizzato). Prendo %s.\n', ...
            strjoin(arrayfun(@(k) ro_sym2str(V(k, :)), kk', 'UniformOutput', false), ', '), ro_sym2str(y.'));
    else
        fprintf('y = %s\n', ro_sym2str(y.'));
    end
    d = simplify(y - x);
    gd = simplify(sum(g .* d));
    fprintf('d = y - x = %s, grad f(x) . d = %s\n', ro_sym2str(d.'), ro_sym2str(gd));
    if (~mx && double(gd) >= -1e-12) || (mx && double(gd) <= 1e-12)
        ro_stile('risultato', 'grad f(x) . d %s 0: x ottimo per il linearizzato, quindi LKKT. STOP.\n', ternario(mx, '<=', '>='));
        righe(end+1, :) = {ro_sym2str(x.'), ro_sym2str(lin), ro_sym2str(y.'), ro_sym2str(d.'), '-', 'STOP'}; %#ok<AGROW>
        break
    end
    phi = subs(f, vars, (x + t * d).');
    [ts, testo] = ro_passo(phi, t, sym(1), opz.obiettivo);
    fprintf('%s\n', testo);
    xn = simplify(x + ts * d);
    fn_ = simplify(subs(f, vars, xn.'));
    ro_stile('risultato', 'Nuovo punto x = x + t d = %s, f = %s\n', ro_sym2str(xn.'), ro_sym2str(fn_));
    righe(end+1, :) = {ro_sym2str(x.'), ro_sym2str(lin), ro_sym2str(y.'), ro_sym2str(d.'), ro_sym2str(ts), ro_sym2str(xn.')}; %#ok<AGROW>
    x = xn;
end
ro_stile('titolo', '\n=== Tabella (come nel compito) ===\n');
ro_tab({'Punto', 'F.o. problema linearizzato', 'Sol. ottima linearizzato', 'Direzione', 'Passo', 'Nuovo punto'}, righe);
ro_risultati('tab', {'Punto', 'F.o. problema linearizzato', 'Sol. ottima linearizzato', 'Direzione', 'Passo', 'Nuovo punto'}, righe);
R = struct('x', x);
end

function [V, att] = vertici(A, b, n, m)
V = sym(zeros(0, n)); att = {};
Ad = double(A);
C = nchoosek(1:m, n);
for r = 1:size(C, 1)
    S = C(r, :);
    if rank(Ad(S, :)) < n, continue; end
    v = A(S, :) \ b(S);
    v = simplify(v);
    if all(double(ro_mul(A, v) - b) <= 1e-9)
        dup = false;
        for k = 1:size(V, 1)
            if norm(double(V(k, :)) - double(v.')) < 1e-9, dup = true; att{k} = [att{k}, ' ', sprintf('%d', S)]; break; end %#ok<AGROW>
        end
        if ~dup
            V(end+1, :) = v.'; %#ok<AGROW>
            att{end+1} = strjoin(arrayfun(@(i) sprintf('%d', i), S, 'UniformOutput', false), ', '); %#ok<AGROW>
        end
    end
end
end

function r = recessione(A, n)
% direzione di recessione (A r <= 0, r ~= 0) se P non e' limitato (solo n = 2)
r = [];
if n ~= 2, return; end
for th = linspace(0, 2 * pi, 3601)
    v = [cos(th); sin(th)];
    if all(A * v <= 1e-12)
        r = v; return
    end
end
end

function s = ternario(c, a, b)
if c, s = a; else, s = b; end
end
