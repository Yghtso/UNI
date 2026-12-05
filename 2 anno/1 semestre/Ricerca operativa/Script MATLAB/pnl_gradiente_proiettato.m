function R = pnl_gradiente_proiettato(f, vars, A, b, x0, npassi, opz)
%PNL_GRADIENTE_PROIETTATO  Metodo del gradiente proiettato su P = {x : A x <= b}.
%
%   R = pnl_gradiente_proiettato(f, vars, A, b, x0)            1 passo, minimo
%   R = pnl_gradiente_proiettato(f, vars, A, b, x0, npassi)
%   R = pnl_gradiente_proiettato(f, vars, A, b, x0, npassi, opz)
%
%   f      : funzione simbolica, vars = [x1 x2]
%   A, b   : vincoli A x <= b (numerici o simbolici; le frazioni vanno bene)
%   x0     : punto iniziale (es. [5/3 2/3])
%   npassi : numero di passi (default 1)
%   opz.obiettivo : 'min' (default) oppure 'max'
%
%   Per ogni passo: vincoli attivi, M, H = I - M'(MM')^-1 M, direzione
%   d = -H grad f (min) oppure d = H grad f (max). Se d = 0:
%   lambda = -(MM')^-1 M grad f; si ferma se lambda >= 0 (min) / <= 0 (max),
%   altrimenti toglie da M la riga con il lambda di segno sbagliato piu' grande
%   in modulo (a parita', la prima). Poi t^ = max spostamento ammissibile
%   = min{(b_i - A_i x)/(A_i d) : A_i d > 0} e passo t che ottimizza
%   phi(t) = f(x + t d) su [0, t^].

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

ro_stile('titolo', '\n================ GRADIENTE PROIETTATO (%s) ================\n', upper(opz.obiettivo));
fprintf('f(x) = %s, grad f = %s\n', ro_sym2str(f), ro_sym2str(gf.'));
stampa_vincoli(A, b);
if mx
    fprintf('Problema di MASSIMO: d = H grad f, lambda = -(MM'')^-1 M grad f, stop se lambda <= 0,\n');
    fprintf('si toglie la riga con lambda > 0 piu'' grande; t massimizza phi(t).\n');
else
    fprintf('Problema di MINIMO: d = -H grad f, lambda = -(MM'')^-1 M grad f, stop se lambda >= 0,\n');
    fprintf('si toglie la riga con lambda < 0 piu'' negativo; t minimizza phi(t).\n');
end

righe = {};
for it = 1:npassi
    ro_stile('passo', '\n--- Passo %d: x = %s ---\n', it, ro_sym2str(x.'));
    Ax = ro_mul(A, x);
    if any(double(Ax - b) > 1e-9)
        ro_stile('avviso', 'ATTENZIONE: x NON appartiene a P (A x <= b violato in %s).\n', strjoin(arrayfun(@(i) sprintf('%d', i), find(double(Ax - b) > 1e-9)', 'UniformOutput', false), ', '));
    end
    I = find(abs(double(Ax - b)) < 1e-9)';
    fx = simplify(subs(f, vars, x.'));
    g = simplify(subs(gf, vars, x.'));
    fprintf('f(x) = %s, grad f(x) = %s\n', ro_sym2str(fx), ro_sym2str(g.'));
    if isempty(I)
        fprintf('Nessun vincolo attivo (punto interno).\n');
    else
        fprintf('Vincoli attivi: %s (%s)\n', strjoin(arrayfun(@(i) sprintf('%d', i), I, 'UniformOutput', false), ', '), ...
            strjoin(arrayfun(@(i) sprintf('%s = %s', ro_sym2str(Ax(i)), ro_sym2str(b(i))), I, 'UniformOutput', false), ', '));
    end
    % righe indipendenti
    if ~isempty(I) && rank(double(A(I, :))) < numel(I)
        fprintf('Righe attive dipendenti: tengo solo righe linearmente indipendenti.\n');
        J = [];
        for i = I
            if rank(double(A([J, i], :))) == numel(J) + 1, J = [J, i]; end %#ok<AGROW>
        end
        I = J;
    end
    Mstr = '-'; Hstr = '-';
    while true
        if isempty(I)
            H = sym(eye(n));
            fprintf('M vuota: H = I.\n');
            Mstr = 'vuota'; Hstr = 'I';
        else
            M = A(I, :);
            MMt = ro_mul(M, M.');
            H = simplify(sym(eye(n)) - ro_mul(ro_mul(M.', inv(MMt)), M));
            fprintf('M = %s, MM'' = %s, H = I - M''(MM'')^-1 M = %s\n', ro_sym2str(M), ro_sym2str(MMt), ro_sym2str(H));
            Mstr = ro_sym2str(M); Hstr = ro_sym2str(H);
        end
        if mx
            d = ro_mul(H, g);
            fprintf('d = H grad f = %s\n', ro_sym2str(d.'));
        else
            d = -ro_mul(H, g);
            fprintf('d = -H grad f = %s\n', ro_sym2str(d.'));
        end
        if any(abs(double(d)) > 1e-12)
            break
        end
        if isempty(I)
            ro_stile('risultato', 'd = 0 con M vuota: grad f(x) = 0, x e'' un punto stazionario. STOP.\n');
            righe(end+1, :) = {ro_sym2str(x.'), Mstr, Hstr, '(0, 0)', '-', '-', 'STOP'}; %#ok<AGROW>
            R = struct('x', x, 'stop', true);
            stampa_tab(righe);
            return
        end
        lam = -ro_mul(ro_mul(inv(ro_mul(M, M.')), M), g);
        fprintf('d = 0: lambda = -(MM'')^-1 M grad f = %s (vincoli %s)\n', ro_sym2str(lam.'), strjoin(arrayfun(@(i) sprintf('%d', i), I, 'UniformOutput', false), ', '));
        ld = double(lam);
        if (~mx && all(ld >= -1e-12)) || (mx && all(ld <= 1e-12))
            fprintf('lambda %s 0: x soddisfa le condizioni LKKT. L''algoritmo si FERMA.\n', ternario(mx, '<=', '>='));
            righe(end+1, :) = {ro_sym2str(x.'), Mstr, Hstr, '(0, 0)', '-', '-', 'STOP (LKKT)'}; %#ok<AGROW>
            R = struct('x', x, 'stop', true, 'lambda', lam);
            stampa_tab(righe);
            return
        end
        if mx
            [~, kk] = max(ld);
        else
            [~, kk] = min(ld);
        end
        fprintf('lambda di segno sbagliato: tolgo da M la riga del vincolo %d (lambda = %s).\n', I(kk), ro_sym2str(lam(kk)));
        righe(end+1, :) = {ro_sym2str(x.'), Mstr, Hstr, '(0, 0)', '-', '-', sprintf('tolgo vincolo %d', I(kk))}; %#ok<AGROW>
        I(kk) = [];
    end
    % massimo spostamento
    Ad = ro_mul(A, d);
    rapp = {};
    that = sym(inf);
    for i = 1:m
        if double(Ad(i)) > 1e-12
            r = simplify((b(i) - Ax(i)) / Ad(i));
            rapp{end+1} = sprintf('vincolo %d: (%s - %s)/(%s) = %s', i, ro_sym2str(b(i)), par(Ax(i)), ro_sym2str(Ad(i)), ro_sym2str(r)); %#ok<AGROW>
            if double(r) < double(that), that = r; end
        end
    end
    fprintf('A d = %s\n', ro_sym2str(Ad.'));
    if isempty(rapp)
        fprintf('Nessun A_i d > 0: t^ = +Inf\n');
    else
        fprintf('t^ = min{(b_i - A_i x)/(A_i d) : A_i d > 0}: %s -> t^ = %s\n', strjoin(rapp, '; '), ro_sym2str(that));
    end
    phi = subs(f, vars, (x + t * d).');
    [ts, testo] = ro_passo(phi, t, that, opz.obiettivo);
    fprintf('%s\n', testo);
    if isinf(double(ts))
        righe(end+1, :) = {ro_sym2str(x.'), Mstr, Hstr, ro_sym2str(d.'), ro_sym2str(that), '+Inf', 'illimitato'}; %#ok<AGROW>
        break
    end
    xn = simplify(x + ts * d);
    fn_ = simplify(subs(f, vars, xn.'));
    ro_stile('risultato', 'Nuovo punto x = x + t d = %s, f = %s\n', ro_sym2str(xn.'), ro_sym2str(fn_));
    righe(end+1, :) = {ro_sym2str(x.'), Mstr, Hstr, ro_sym2str(d.'), ro_sym2str(that), ro_sym2str(ts), ro_sym2str(xn.')}; %#ok<AGROW>
    x = xn;
end
stampa_tab(righe);
R = struct('x', x, 'stop', false);
end

function stampa_tab(righe)
ro_stile('titolo', '\n=== Tabella (come nel compito) ===\n');
ro_tab({'Punto', 'Matrice M', 'Matrice H', 'Direzione', 'Max spostamento', 'Passo', 'Nuovo punto'}, righe);
end

function stampa_vincoli(A, b)
for i = 1:size(A, 1)
    fprintf('(%d)  %s x <= %s\n', i, ro_sym2str(A(i, :)), ro_sym2str(b(i)));
end
end

function s = par(v)
s = ro_sym2str(v);
if double(v) < 0, s = ['(', s, ')']; end
end

function s = ternario(c, a, b)
if c, s = a; else, s = b; end
end
