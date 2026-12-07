function R = reti_flusso_massimo(archi, u, s, t, x, opz)
%RETI_FLUSSO_MASSIMO  Flusso massimo da s a t: controllo del flusso dato,
%   passo/i del simplesso su reti (arco fittizio (t,s) di costo -1 e
%   capacita' M) e algoritmo FFEK con taglio di capacita' minima.
%
%   R = reti_flusso_massimo(archi, u, s, t, x)
%   R = reti_flusso_massimo(archi, u, s, t, x, opz)
%
%   archi : m x 2 (ordine lessicografico)
%   u     : capacita'
%   s, t  : sorgente e pozzo (di solito 1 e n)
%   x     : flusso dato, con m componenti oppure m+1 (l'ultima e' x_ts = v,
%           come nel compito). [] se non c'e' un flusso dato.
%   opz.npassi : passi del simplesso da fare dal flusso dato (default 1,
%                Inf = fino all'ottimo, 0 = nessuno)
%   opz.ffek   : 'dato' (parte dal flusso dato, default se ammissibile),
%                'zero' (parte dal flusso nullo), 'entrambi'
%   opz.base   : (facoltativo) struct con campi T e U per scegliere la base
%                quando il flusso dato e' degenere
%
%   FFEK: visita in ampiezza (coda FIFO) da s sul grafo residuo; da ogni nodo
%   si guardano i vicini in ordine crescente di indice, sia archi in avanti
%   (r = u - x > 0) sia archi all'indietro (r = x > 0).

if nargin < 6, opz = struct(); end
if ~isfield(opz, 'npassi'), opz.npassi = 1; end
u = u(:);
[archi, ord] = sortrows(archi);
u = u(ord);
m = size(archi, 1);
n = max(archi(:));
bigM = 1e6;
ro_stile('titolo', '\n================ FLUSSO MASSIMO da %d a %d ================\n', s, t);

dato_ok = false;
if ~isempty(x)
    x = x(:)';
    if numel(x) == m + 1
        xts = x(end); x = x(1:m);
    else
        xts = NaN;
    end
    x = x(:);
    x = x(ord);
    fprintf('Flusso dato x = (%s', strjoin(arrayfun(@(q) ro_num(q), x', 'UniformOutput', false), ', '));
    if ~isnan(xts), fprintf(' | %s)\n', ro_num(xts)); else, fprintf(')\n'); end
    dato_ok = controlla(archi, u, s, t, x, xts, n);
    if ~dato_ok
        ro_stile('risultato', '>>> Il flusso dato NON e'' ammissibile: il passo del simplesso NON si puo'' fare.\n');
        ro_risultati('riga', 'Flusso dato NON ammissibile: niente passo del simplesso.');
    end
end
if ~isfield(opz, 'ffek')
    if dato_ok, opz.ffek = 'dato'; else, opz.ffek = 'zero'; end
end

R = struct();
if dato_ok && opz.npassi > 0
    v = sum(x(archi(:, 1) == s)) - sum(x(archi(:, 2) == s));
    % rete aumentata con l'arco (t,s)
    A2 = [archi; t s]; c2 = [zeros(m, 1); -1]; u2 = [u; bigM]; x2 = [x; v];
    fprintf('\nArco (%d,%d) con costo -1 e capacita'' M; altri costi 0, bilanci 0.\n', t, s);
    [T, U, ok] = base_da_flusso(A2, u2, x2, n, opz);
    if ok
        o2 = struct('maxflow', true, 'bigM', bigM, 'unicita', false, 'correggi', false);
        Rs = reti_simplesso(A2, c2, u2, zeros(n, 1), T, U, opz.npassi, o2);
        vfin = Rs.x(end);
        ro_stile('risultato', '\nv dopo il/i passo/i = %s\n', ro_num(vfin));
        ro_risultati('riga', 'v dopo il passo del simplesso = %s', ro_num(vfin));
        Ns = find(Rs.pi == Rs.pi(s))';
        ro_stile('risultato', 'Taglio dal potenziale (pi = pi_%d): Ns = {%s}, capacita'' %s\n', ...
            s, strjoin(arrayfun(@(q) sprintf('%d', q), Ns, 'UniformOutput', false), ', '), ro_num(cap_taglio(archi, u, Ns)));
        R.simplesso = Rs;
    end
end

% FFEK
if any(strcmpi(opz.ffek, {'dato', 'entrambi'})) && dato_ok
    ro_stile('passo', '\n---- FFEK partendo dal flusso dato ----\n');
    R.ffek = ffek(archi, u, s, t, x, n);
end
if any(strcmpi(opz.ffek, {'zero', 'entrambi'})) || ~dato_ok
    ro_stile('passo', '\n---- FFEK partendo dal flusso nullo ----\n');
    R.ffek0 = ffek(archi, u, s, t, zeros(m, 1), n);
end
end

% =====================================================================
function ok = controlla(archi, u, s, t, x, xts, n)
ok = true;
fprintf('Bilanci (entrante - uscente = 0, nodi diversi da %d e %d):\n', s, t);
for v = 1:n
    if v == s || v == t, continue; end
    ent = sum(x(archi(:, 2) == v)); usc = sum(x(archi(:, 1) == v));
    if ent == usc, esito = 'ok'; else, esito = 'NO'; ok = false; end
    fprintf('   nodo %d: entrante %s, uscente %s  %s\n', v, ro_num(ent), ro_num(usc), esito);
end
cattivi = find(x < 0 | x > u)';
if isempty(cattivi)
    fprintf('Capacita'': 0 <= x <= u su tutti gli archi: ok\n');
else
    ok = false;
    for k = cattivi
        fprintf('Capacita'' VIOLATA: x%d%d = %s ma u%d%d = %s\n', archi(k, 1), archi(k, 2), ro_num(x(k)), archi(k, 1), archi(k, 2), ro_num(u(k)));
    end
end
v = sum(x(archi(:, 1) == s)) - sum(x(archi(:, 2) == s));
vt = sum(x(archi(:, 2) == t)) - sum(x(archi(:, 1) == t));
fprintf('Valore: uscente da %d = %s, entrante in %d = %s', s, ro_num(v), t, ro_num(vt));
if ~isnan(xts)
    fprintf(', x_%d%d dato = %s', t, s, ro_num(xts));
    if xts ~= v, ok = false; fprintf('  (NON coincide!)'); end
end
fprintf('\n');
if v ~= vt, ok = false; end
end

function [T, U, ok] = base_da_flusso(A2, u2, x2, n, opz)
mm = size(A2, 1);
interni = find(x2 > 0 & x2 < u2)';
saturi = find(x2 == u2)';
nulli = find(x2 == 0)';
f = @(ks) strjoin(arrayfun(@(k) sprintf('(%d,%d)', A2(k, 1), A2(k, 2)), ks, 'UniformOutput', false), ' ');
ro_stile('passo', '\nClassificazione degli archi (compreso (%d,%d)):\n', A2(end, 1), A2(end, 2));
ro_tab({'', 'archi'}, {'0 < x < u (devono stare in T)', f(interni); 'x = u (in U, o in T se degenere)', f(saturi); 'x = 0 (in L, o in T se degenere)', f(nulli)});
ok = true;
T = []; U = [];
if ~foresta(A2(interni, :), n)
    ro_stile('risultato', 'Archi con 0 < x < u: c''e'' un CICLO -> flusso NON di base, niente passo del simplesso (FFEK resta possibile).\n');
    ro_risultati('riga', 'Flusso dato NON di base (ciclo tra gli archi con 0 < x < u): niente passo del simplesso.');
    ok = false;
    return
end
if numel(interni) == n - 1
    ro_stile('risultato', 'Archi con 0 < x < u: n - 1 = %d, albero -> base NON degenere (unica).\n', n - 1);
    T = A2(interni, :); U = A2(saturi, :);
    ro_risultati('riga', 'Flusso dato di base, NON degenere: T = %s   U = %s', f(interni), f(saturi));
    return
end
fprintf('Archi con 0 < x < u: %d < n - 1 = %d, senza cicli -> DEGENERE. Basi possibili:\n', numel(interni), n - 1);
altri = sort([saturi, nulli]);
combo = nchoosek(altri, n - 1 - numel(interni));
basi = {};
for r = 1:size(combo, 1)
    Tk = sort([interni, combo(r, :)]);
    if foresta(A2(Tk, :), n)
        basi{end+1} = Tk; %#ok<AGROW>
    end
end
for r = 1:numel(basi)
    fprintf('   T%d = %s   U = %s\n', r, f(basi{r}), f(setdiff(saturi, basi{r})));
end
if isfield(opz, 'base')
    T = opz.base.T; U = opz.base.U;
    fprintf('Uso la base scelta in opz.base.\n');
    ro_risultati('riga', 'Flusso dato DEGENERE (%d basi possibili): uso la base scelta in opz.base.', numel(basi));
else
    Tk = basi{1};
    T = A2(Tk, :); U = A2(setdiff(saturi, Tk), :);
    fprintf('Uso la prima (T1). Per sceglierne un''altra: opz.base = struct(''T'', [...], ''U'', [...]).\n');
    ro_risultati('riga', 'Flusso dato DEGENERE (%d basi possibili): uso T1 = %s', numel(basi), f(Tk));
end
end

function ok = foresta(A, n)
padre = 1:n; ok = true;
for k = 1:size(A, 1)
    r1 = rad(padre, A(k, 1)); r2 = rad(padre, A(k, 2));
    if r1 == r2, ok = false; return; end
    padre(r1) = r2;
end
end

function r = rad(padre, i)
r = i;
while padre(r) ~= r, r = padre(r); end
end

function cp = cap_taglio(archi, u, Ns)
cp = 0;
for k = 1:size(archi, 1)
    if any(Ns == archi(k, 1)) && ~any(Ns == archi(k, 2))
        cp = cp + u(k);
    end
end
end

function R = ffek(archi, u, s, t, x, n)
m = size(archi, 1);
v = sum(x(archi(:, 1) == s)) - sum(x(archi(:, 2) == s));
fprintf('Residuo: r_ij = u_ij - x_ij, r_ji = x_ij. Visita in ampiezza da %d (FIFO, vicini crescenti).\n', s);
righe = {};
ric = 0;
while true
    ric = ric + 1;
    prec = zeros(1, n); arcp = zeros(1, n); sg = zeros(1, n); res = zeros(1, n);
    vis = false(1, n); vis(s) = true;
    coda = s; ordine = s;
    det = {};
    while ~isempty(coda) && ~vis(t)
        i = coda(1); coda(1) = [];
        cand = [];  % [j, k, segno, r]
        for k = 1:m
            if archi(k, 1) == i && u(k) - x(k) > 0
                cand(end+1, :) = [archi(k, 2), k, 1, u(k) - x(k)]; %#ok<AGROW>
            end
            if archi(k, 2) == i && x(k) > 0
                cand(end+1, :) = [archi(k, 1), k, -1, x(k)]; %#ok<AGROW>
            end
        end
        if ~isempty(cand), cand = sortrows(cand, [1 2]); end
        parti = {};
        for r = 1:size(cand, 1)
            j = cand(r, 1);
            if ~vis(j)
                vis(j) = true; prec(j) = i; arcp(j) = cand(r, 2); sg(j) = cand(r, 3); res(j) = cand(r, 4);
                coda(end+1) = j; ordine(end+1) = j; %#ok<AGROW>
                if cand(r, 3) > 0
                    parti{end+1} = sprintf('%d (r%d%d = %s)', j, i, j, ro_num(cand(r, 4))); %#ok<AGROW>
                else
                    parti{end+1} = sprintf('%d (all''indietro su (%d,%d), r = x = %s)', j, j, i, ro_num(cand(r, 4))); %#ok<AGROW>
                end
            end
        end
        if isempty(parti)
            det{end+1} = sprintf('da %d: nessun nuovo nodo', i); %#ok<AGROW>
        else
            det{end+1} = sprintf('da %d: raggiungo %s', i, strjoin(parti, ', ')); %#ok<AGROW>
        end
    end
    fprintf('Ricerca %d: %s\n', ric, strjoin(det, '; '));
    if ~vis(t)
        Ns = find(vis);
        ro_stile('risultato', '   %d non raggiungibile: STOP.\n', t);
        break
    end
    cam = t; w = t; ds = [];
    indietro = {};
    while w ~= s
        ds(end+1) = res(w); %#ok<AGROW>
        if sg(w) < 0
            indietro{end+1} = sprintf('(%d,%d)', archi(arcp(w), 1), archi(arcp(w), 2)); %#ok<AGROW>
        end
        w = prec(w); cam = [w, cam]; %#ok<AGROW>
    end
    delta = min(ds);
    w = t;
    while w ~= s
        x(arcp(w)) = x(arcp(w)) + sg(w) * delta;
        w = prec(w);
    end
    v = v + delta;
    nome = strjoin(arrayfun(@(q) sprintf('%d', q), cam, 'UniformOutput', false), '-');
    fprintf('   cammino %s, delta = min{%s} = %s', nome, strjoin(arrayfun(@(q) ro_num(q), fliplr(ds), 'UniformOutput', false), ', '), ro_num(delta));
    if ~isempty(indietro)
        fprintf('  (all''indietro: %s)', strjoin(fliplr(indietro), ' '));
    end
    fprintf('\n');
    righe(end+1, :) = {nome, ro_num(delta), ['(', strjoin(arrayfun(@(q) ro_num(q), x', 'UniformOutput', false), ', '), ')'], ro_num(v)}; %#ok<AGROW>
end
if ~isempty(righe)
    ro_tab({'cammino aumentante', 'delta', 'x', 'v'}, righe);
    ro_risultati('riga', 'FFEK:'); ro_risultati('tab', {'cammino aumentante', 'delta', 'x', 'v'}, righe);
else
    fprintf('Nessun cammino aumentante: il flusso di partenza e'' gia'' massimo.\n');
end
Nt = setdiff(1:n, Ns);
ro_stile('risultato', 'Flusso massimo: v = %s, x = (%s)\n', ro_num(v), strjoin(arrayfun(@(q) ro_num(q), x', 'UniformOutput', false), ', '));
ka = find(ismember(archi(:, 1), Ns) & ismember(archi(:, 2), Nt))';
cp = sum(u(ka));
ro_stile('risultato', 'Taglio minimo: Ns = {%s}, Nt = {%s}\n', strjoin(arrayfun(@(q) sprintf('%d', q), Ns, 'UniformOutput', false), ', '), ...
    strjoin(arrayfun(@(q) sprintf('%d', q), Nt, 'UniformOutput', false), ', '));
fprintf('u(Ns,Nt) = %s = %s', strjoin(arrayfun(@(k) sprintf('u%d%d', archi(k, 1), archi(k, 2)), ka, 'UniformOutput', false), ' + '), ...
    strjoin(arrayfun(@(k) ro_num(u(k)), ka, 'UniformOutput', false), ' + '));
fprintf(' = %s', ro_num(cp));
if cp == v
    fprintf(' = v\n');
else
    fprintf(' ~= v ??? (controllare)\n');
end
ki = find(ismember(archi(:, 1), Nt) & ismember(archi(:, 2), Ns))';
if ~isempty(ki)
    fprintf('Archi da Nt a Ns (flusso 0): %s\n', strjoin(arrayfun(@(k) sprintf('x%d%d = %s', archi(k, 1), archi(k, 2), ro_num(x(k))), ki, 'UniformOutput', false), ', '));
end
stt = repmat({'0<x<u'}, 1, m); stt(abs(x - u) < 1e-9) = {'saturo'}; stt(abs(x) < 1e-9) = {'vuoto'};
ksat = find(abs(x - u) < 1e-9)';
ro_flusso('SOLUZIONE: flusso massimo (FFEK)', archi, x, u, stt, ...
    {sprintf('valore del flusso v = %s', ro_num(v)), ...
     sprintf('taglio minimo: Ns = {%s}, Nt = {%s}, capacita'' %s', strjoin(arrayfun(@(q) sprintf('%d', q), Ns, 'UniformOutput', false), ', '), ...
             strjoin(arrayfun(@(q) sprintf('%d', q), Nt, 'UniformOutput', false), ', '), ro_num(cp)), ...
     sprintf('archi saturi (x = u): %s', strjoin(arrayfun(@(k) sprintf('(%d,%d)', archi(k, 1), archi(k, 2)), ksat, 'UniformOutput', false), ' '))});
R = struct('x', x, 'v', v, 'Ns', Ns, 'Nt', Nt, 'capacita', cp);
end
