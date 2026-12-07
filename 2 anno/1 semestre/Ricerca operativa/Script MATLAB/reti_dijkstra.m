function R = reti_dijkstra(archi, c, radice)
%RETI_DIJKSTRA  Albero dei cammini minimi con Dijkstra (convenzioni del corso).
%
%   R = reti_dijkstra(archi, c)          radice = 1
%   R = reti_dijkstra(archi, c, radice)
%
%   Stampa la tabella delle iterazioni (nodo visitato, pi e p di ogni nodo,
%   insieme Q), gli aggiornamenti fatti a ogni iterazione, l'albero, il
%   flusso corrispondente (b_radice = -(n-1), b_i = 1 per gli altri nodi, nodi
%   raggiungibili), il controllo di Bellman e se l'albero e' unico.
%   Regole: si estrae da Q il nodo con pi minimo (a parita' quello di indice
%   minimo); si aggiorna solo se pi_i + c_ij < pi_j (strettamente).
%   Inizializzazione: pi_radice = 0, pi = +Inf, p = -1 per gli altri nodi.

if nargin < 3, radice = 1; end
c = c(:);
[archi, ord] = sortrows(archi);
c = c(ord);
m = size(archi, 1);
n = max(archi(:));
ro_stile('titolo', '\n================ DIJKSTRA (radice %d) ================\n', radice);
if any(c < 0)
    ro_stile('avviso', 'ATTENZIONE: ci sono costi negativi, Dijkstra NON e'' garantito corretto.\n');
end
pi_ = inf(n, 1); p = -ones(n, 1);
pi_(radice) = 0; p(radice) = 0;
Q = radice;
visitati = [];
col = {};
it = 0;
log = {};
while ~isempty(Q)
    it = it + 1;
    qs = sort(Q);
    [~, pos] = min(pi_(qs));
    i = qs(pos);
    pari = qs(pi_(qs) == pi_(i));
    Q(Q == i) = [];
    visitati(end+1) = i; %#ok<AGROW>
    righe_it = {};
    if numel(pari) > 1
        righe_it{end+1} = sprintf('parita'' tra i nodi %s (pi = %s): estraggo %d (indice minimo)', ...
            strjoin(arrayfun(@(t) sprintf('%d', t), pari, 'UniformOutput', false), ', '), ro_num(pi_(i)), i); %#ok<AGROW>
    end
    for k = find(archi(:, 1) == i)'
        j = archi(k, 2);
        nuovo = pi_(i) + c(k);
        if any(visitati == j)
            righe_it{end+1} = sprintf('arco (%d,%d): %d gia'' visitato', i, j, j); %#ok<AGROW>
            continue
        end
        if nuovo < pi_(j)
            vecchio = pi_(j);
            pi_(j) = nuovo; p(j) = i;
            if ~any(Q == j), Q(end+1) = j; end %#ok<AGROW>
            righe_it{end+1} = sprintf('arco (%d,%d): pi%d = %s + %s = %s < %s  -> AGGIORNO pi%d = %s, p%d = %d', ...
                i, j, j, ro_num(pi_(i)), ro_num(c(k)), ro_num(nuovo), ro_num(vecchio), j, ro_num(nuovo), j, i); %#ok<AGROW>
        else
            righe_it{end+1} = sprintf('arco (%d,%d): %s + %s = %s >= pi%d = %s  -> niente', ...
                i, j, ro_num(pi_(i)), ro_num(c(k)), ro_num(nuovo), j, ro_num(pi_(j))); %#ok<AGROW>
        end
    end
    if isempty(find(archi(:, 1) == i, 1))
        righe_it{end+1} = sprintf('il nodo %d non ha archi uscenti', i); %#ok<AGROW>
    end
    log{end+1} = righe_it; %#ok<AGROW>
    colonna = cell(n + 1, 1);
    colonna{1} = sprintf('%d', i);
    for v = 1:n
        if v == radice, colonna{v + 1} = ''; continue; end
        colonna{v + 1} = sprintf('%s, %d', ro_num(pi_(v)), p(v));
    end
    qq = sort(Q);
    if isempty(qq)
        colonna{n + 2} = 'vuoto';
    else
        colonna{n + 2} = strjoin(arrayfun(@(t) sprintf('%d', t), qq, 'UniformOutput', false), ', ');
    end
    col{end+1} = colonna; %#ok<AGROW>
end

fprintf('Inizio: pi%d = 0, p%d = 0; altri pi = +Inf, p = -1; Q = {%d}\n', radice, radice, radice);
for t = 1:numel(log)
    fprintf('iter %d (estraggo %s):\n', t, col{t}{1});
    for r = 1:numel(log{t})
        fprintf('   %s\n', log{t}{r});
    end
end

righe = cell(n + 1, numel(col) + 1);
righe{1, 1} = 'nodo visitato';
nr = 1;
for v = 1:n
    if v == radice, continue; end
    nr = nr + 1;
    righe{nr, 1} = sprintf('nodo %d: pi, p', v);
end
righe{nr + 1, 1} = 'insieme Q';
for t = 1:numel(col)
    righe{1, t + 1} = col{t}{1};
    r = 1;
    for v = 1:n
        if v == radice, continue; end
        r = r + 1;
        righe{r, t + 1} = col{t}{v + 1};
    end
    righe{r + 1, t + 1} = col{t}{n + 2};
end
righe = righe(1:nr + 1, :);
intest = [{''}, arrayfun(@(t) sprintf('iter %d', t), 1:numel(col), 'UniformOutput', false)];
ro_stile('titolo', '\nTabella:\n');
ro_tab(intest, righe);
ro_risultati('riga', 'Tabella di Dijkstra:'); ro_risultati('tab', intest, righe);

% albero e flusso
raggiunti = find(~isinf(pi_))';
Tk = [];
for v = raggiunti
    if v == radice, continue; end
    Tk(end+1) = find(archi(:, 1) == p(v) & archi(:, 2) == v); %#ok<AGROW>
end
Tk = sort(Tk);
ro_stile('risultato', '\nAlbero dei cammini minimi: T = %s\n', strjoin(arrayfun(@(k) sprintf('(%d,%d)', archi(k, 1), archi(k, 2)), Tk, 'UniformOutput', false), ' '));
fprintf('pi = (%s)\n', strjoin(arrayfun(@(t) ro_num(t), pi_', 'UniformOutput', false), ', '));
fprintf('p  = (%s)\n', strjoin(arrayfun(@(t) sprintf('%d', t), p', 'UniformOutput', false), ', '));
nonr = setdiff(1:n, raggiunti);
if ~isempty(nonr)
    fprintf('Nodi NON raggiungibili da %d: %s (pi = +Inf)\n', radice, strjoin(arrayfun(@(t) sprintf('%d', t), nonr, 'UniformOutput', false), ', '));
end
fprintf('Cammini:\n');
for v = raggiunti
    if v == radice, continue; end
    cam = v; w = v;
    while w ~= radice
        w = p(w); cam = [w, cam]; %#ok<AGROW>
    end
    fprintf('   %d: %s  (costo %s)\n', v, strjoin(arrayfun(@(t) sprintf('%d', t), cam, 'UniformOutput', false), '-'), ro_num(pi_(v)));
end

% flusso: ogni nodo raggiunto (non radice) riceve 1 unita'
x = zeros(m, 1);
for v = raggiunti
    if v == radice, continue; end
    w = v;
    while w ~= radice
        k = find(archi(:, 1) == p(w) & archi(:, 2) == w);
        x(k) = x(k) + 1;
        w = p(w);
    end
end
nr_ = numel(raggiunti) - 1;
fprintf('\nFlusso (b%d = -%d, b_i = 1): x_ij = nodi del sottoalbero di j\n', radice, nr_);
fprintf('x = (%s)\n', strjoin(arrayfun(@(t) ro_num(t), x', 'UniformOutput', false), ', '));
fprintf('ordine archi: %s\n', strjoin(arrayfun(@(k) sprintf('(%d,%d)', archi(k, 1), archi(k, 2)), 1:m, 'UniformOutput', false), ' '));
fprintf('c''x = %s = somma dei pi = %s\n', ro_num(c' * x), ro_num(sum(pi_(raggiunti))));

% Bellman e unicita'
ro_stile('passo', '\nControllo Bellman fuori dall''albero (c^pi >= 0):\n');
righe = {};
zeri = [];
for k = 1:m
    if any(Tk == k), continue; end
    i = archi(k, 1); j = archi(k, 2);
    if isinf(pi_(i)), continue; end
    cp = c(k) + pi_(i) - pi_(j);
    nota = '';
    if cp == 0
        nota = '= 0: cammino alternativo';
        zeri(end+1) = k; %#ok<AGROW>
    elseif cp < 0
        nota = 'NEGATIVO (errore: costi negativi?)';
    end
    righe(end+1, :) = {sprintf('(%d,%d)', i, j), sprintf('%s + %s - %s = %s', ro_num(c(k)), ro_num(pi_(i)), ro_num(pi_(j)), ro_num(cp)), nota}; %#ok<AGROW>
end
if ~isempty(righe)
    ro_tab({'Arco', 'c^pi', 'nota'}, righe);
end
if isempty(zeri)
    ro_stile('risultato', 'Tutti c^pi > 0: albero UNICO.\n');
else
    ro_stile('risultato', 'Albero NON unico:\n');
    for k = zeri
        i = archi(k, 1); j = archi(k, 2);
        k_old = find(archi(:, 1) == p(j) & archi(:, 2) == j);
        T2 = sort([Tk(Tk ~= k_old), k]);
        fprintf('   (%d,%d) -> (%d,%d) (via %d costa ancora %s): T'' = %s\n', ...
            p(j), j, i, j, i, ro_num(pi_(j)), strjoin(arrayfun(@(t) sprintf('(%d,%d)', archi(t, 1), archi(t, 2)), T2, 'UniformOutput', false), ' '));
        ro_risultati('riga', 'Albero alternativo: T'' = %s', strjoin(arrayfun(@(t) sprintf('(%d,%d)', archi(t, 1), archi(t, 2)), T2, 'UniformOutput', false), ' '));
    end
end
st = repmat({'-'}, 1, m); st(Tk) = {'T'};
pd = {sprintf('T = %s   (%s)', strjoin(arrayfun(@(k) sprintf('(%d,%d)', archi(k, 1), archi(k, 2)), Tk, 'UniformOutput', false), ' '), ternario(isempty(zeri), 'albero UNICO', 'albero NON unico')), ...
      sprintf('costo c''x = %s', ro_num(c' * x))};
ro_flusso('SOLUZIONE: albero dei cammini minimi e flusso', archi, x, [], st, pd);
nod = {'nodo'; 'pi'; 'p'};
for v = 1:n
    nod(:, end+1) = {sprintf('%d', v); ro_num(pi_(v)); sprintf('%d', p(v))}; %#ok<AGROW>
end
ro_tab(nod(1, :), nod(2:end, :), 'risultato');
ro_risultati('tab', nod(1, :), nod(2:end, :));
R = struct('pi', pi_, 'p', p, 'T', archi(Tk, :), 'x', x, 'costo', c' * x, 'unico', isempty(zeri));
end

function s = ternario(c, a, b)
if c, s = a; else, s = b; end
end
