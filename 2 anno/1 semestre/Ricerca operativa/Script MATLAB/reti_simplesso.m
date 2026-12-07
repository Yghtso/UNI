function R = reti_simplesso(archi, c, u, b, T, U, npassi, opz)
%RETI_SIMPLESSO  Simplesso su reti (capacitate o no), convenzioni del corso.
%
%   R = reti_simplesso(archi, c, u, b, T, U, npassi)
%   R = reti_simplesso(archi, c, u, b, T, U, npassi, opz)
%
%   archi  : m x 2, archi (i,j) in ordine lessicografico (vengono ordinati se serve)
%   c, u   : costi e capacita' (u = Inf per archi senza capacita')
%   b      : bilanci dei nodi (entrante - uscente = b_i, b_i < 0 = sorgente)
%   T      : (n-1) x 2, archi dell'albero di copertura
%   U      : archi saturi (x = u); [] se nessuno. Tutti gli altri archi sono in L.
%   npassi : passi del simplesso da fare. 0 = solo analisi della base,
%            Inf = fino all'ottimo.
%
%   opz.obiettivo : 'min' (default) oppure 'max' (si lavora con -c)
%   opz.radice    : nodo radice per i potenziali (default 1, pi_radice = 0)
%   opz.correggi  : true (default). Se il flusso di base non e' ammissibile
%                   prova a spostare un arco tra L e U e, se trova una base
%                   ammissibile, continua da li'.
%   opz.unicita   : true (default). All'ottimo controlla se il flusso ottimo
%                   e' unico e, se no, ne calcola un altro.
%
%   Convenzioni: flusso con la visita posticipata per foglie (si toglie ogni
%   volta la foglia di indice minimo), potenziali con la visita anticipata
%   dalla radice, c^pi_ij = c_ij + pi_i - pi_j, Bellman: c^pi >= 0 su L,
%   c^pi <= 0 su U. Arco entrante: il primo che viola Bellman in ordine
%   lessicografico. Ciclo concorde a k se k in L, discorde se k in U.
%   theta+ = min(u - x) sui concordi, theta- = min(x) sui discordi.
%   Arco uscente: il primo (ordine lessicografico) tra quelli che si bloccano.
%
%   Uscita R: x, pi, T, U, costo, ottimo (true/false), passi (tabella).

if nargin < 8, opz = struct(); end
if ~isfield(opz, 'obiettivo'), opz.obiettivo = 'min'; end
if ~isfield(opz, 'radice'), opz.radice = 1; end
if ~isfield(opz, 'correggi'), opz.correggi = true; end
if ~isfield(opz, 'unicita'), opz.unicita = true; end
if ~isfield(opz, 'bigM'), opz.bigM = Inf; end          % uso interno (flusso massimo)
if ~isfield(opz, 'maxflow'), opz.maxflow = false; end  % uso interno (flusso massimo)
if ~isfield(opz, 'silenzioso'), opz.silenzioso = false; end

c = c(:); u = u(:); b = b(:);
m = size(archi, 1);
n = max([archi(:); numel(b)]);
if numel(b) < n, b(end+1:n) = 0; end
if ~opz.maxflow
    [archi, ord] = sortrows(archi);
    c = c(ord); u = u(ord);
end
if strcmpi(opz.obiettivo, 'max')
    stampa(opz, '\nProblema di MASSIMO: max c''x = -min (-c)''x. Lavoro con i costi -c.\n');
    c = -c;
end

st = zeros(m, 1);                      % 0 = L, 1 = T, 2 = U
for k = 1:size(T, 1), st(idx(archi, T(k, :))) = 1; end
for k = 1:size(U, 1), st(idx(archi, U(k, :))) = 2; end

if ~opz.silenzioso
    ro_stile('titolo', '\n================ SIMPLESSO SU RETI ================\n');
    stampa_dati(archi, c, u, b, opz);
end

if sum(st == 1) ~= n - 1 || ~e_albero(archi(st == 1, :), n)
    error('T non e'' un albero di copertura (servono %d archi senza cicli che toccano tutti i nodi).', n - 1);
end

passi = struct('T', {}, 'U', {}, 'x', {}, 'costo', {}, 'pi', {}, 'degx', {}, ...
               'degpi', {}, 'k', {}, 'tp', {}, 'tm', {}, 'h', {});
p = 0;
ottimo = false;
while true
    % ---------- flusso di base ----------
    stampa_s(opz, 'passo', '\n----- Base %d -----\n', p);
    stampa(opz, 'T = %s   U = %s   L = %s\n', insieme(archi, st == 1), insieme(archi, st == 2), insieme(archi, st == 0));
    x = flusso_base(archi, u, b, st, n, opz);
    amm = all(x >= -1e-9) && all(x <= u + 1e-9);
    if ~amm
        stampa(opz, '\nIl flusso di base NON e'' ammissibile: ');
        cattivi = find(x < -1e-9 | x > u + 1e-9)';
        for k = cattivi
            stampa(opz, '%s = %s (capacita'' %s)  ', nx(archi, k), ro_num(x(k), opz.bigM), ro_num(u(k), opz.bigM));
        end
        stampa(opz, '\n');
        [pi_, ~] = potenziali(archi, c, st, n, opz);
        tab_bellman(archi, c, st, pi_, opz);
        if p == 0 && opz.correggi
            st = correggi_base(archi, u, b, st, n, opz);
            if isempty(st)
                R = struct('x', x, 'pi', pi_, 'ammissibile', false, 'passi', passi);
                return
            end
            continue
        end
        R = struct('x', x, 'pi', pi_, 'ammissibile', false, 'passi', passi);
        return
    end
    degx = any(st == 1 & (abs(x) < 1e-9 | abs(x - u) < 1e-9));
    costo = c' * x;
    % ---------- potenziale ----------
    [pi_, ~] = potenziali(archi, c, st, n, opz);
    cpi = c + pi_(archi(:, 1)) - pi_(archi(:, 2));
    [viol, degpi] = tab_bellman(archi, c, st, pi_, opz);
    if ~opz.silenzioso
        ro_flusso(sprintf('Flusso della base %d', p), archi, x, u, st, piede_costo(costo, x, opz), bm(opz));
    end

    passo = struct('T', insieme(archi, st == 1), 'U', insieme(archi, st == 2), ...
        'x', vec(x, opz), 'costo', ro_num(costo, opz.bigM), 'pi', vecp(pi_), ...
        'degx', sino(degx), 'degpi', sino(degpi), 'k', '-', 'tp', '-', 'tm', '-', 'h', '-');

    if p == 0
        % tabella riassuntiva della base data
        if isempty(viol)
            ott = 'SI';
        elseif ~degx
            ott = 'NO';
        elseif opz.silenzioso
            ott = '?';   % calcolo interno: non serve (evita la ricorsione)
        else
            ott = ottimo_da_confronto(archi, c, u, b, st, n, costo, opz);
        end
        stampa(opz, '\n');
        if ~opz.silenzioso
            ro_stile('passo', 'Risposte (tabella del compito):\n');
            tabR = {['x = ', vec(x, opz)], insieme(archi, st == 1), insieme(archi, st == 2), 'SI', sino(degx), ott; ...
                 ['pi = ', vecp(pi_)], insieme(archi, st == 1), insieme(archi, st == 2), sino(isempty(viol)), sino(degpi), ott};
            ro_tab({'Vettore', 'Archi di T', 'Archi di U', 'Ammissibile', 'Degenere', 'Ottimo'}, tabR);
            ro_risultati('riga', 'Base data:');
            ro_risultati('tab', {'Vettore', 'Archi di T', 'Archi di U', 'Ammissibile', 'Degenere', 'Ottimo'}, tabR);
            spiega_ottimo(degx, viol, opz);
        end
    end

    if isempty(viol)
        stampa_s(opz, 'risultato', '\n>>> Bellman soddisfatta su tutti gli archi: il flusso e'' OTTIMO (costo %s).\n', ro_num(costo, opz.bigM));
        ottimo = true;
        passi(end+1) = passo; %#ok<AGROW>
        if opz.unicita && ~opz.silenzioso
            unicita(archi, c, u, st, x, cpi, n, opz);
        end
        break
    end
    if p >= npassi
        passi(end+1) = passo; %#ok<AGROW>
        break
    end
    if p >= 100
        stampa_s(opz, 'avviso', '\nInterrotto dopo 100 passi (limite di sicurezza contro i cicli).\n');
        passi(end+1) = passo; %#ok<AGROW>
        break
    end
    % ---------- un passo ----------
    p = p + 1;
    stampa_s(opz, 'passo', '\n=== Passo %d ===\n', p);
    [st, x, info] = un_passo(archi, c, u, st, x, cpi, viol, n, costo, opz);
    if isempty(info)
        passi(end+1) = passo; %#ok<AGROW>
        break
    end
    passo.k = info.k; passo.tp = info.tp; passo.tm = info.tm; passo.h = info.h;
    passi(end+1) = passo; %#ok<AGROW>
end

% ---------- tabella dei passi ----------
if ~opz.silenzioso && numel(passi) > 1 || (~opz.silenzioso && ~strcmp(passi(1).k, '-'))
    ro_stile('titolo', '\n=== Tabella dei passi (come nel compito) ===\n');
    np = numel(passi);
    nomi = {'Archi di T', 'Archi di U', 'x', 'costo di x', 'pi', 'flusso degenere?', ...
        'potenziale degenere?', 'k (arco entrante)', 'theta+ (archi concordi)', ...
        'theta- (archi discordi)', 'h (arco uscente)'};
    campi = {'T', 'U', 'x', 'costo', 'pi', 'degx', 'degpi', 'k', 'tp', 'tm', 'h'};
    if np <= 3
        intest = [{''}, arrayfun(@(q) etichetta(passi, q, ottimo), 1:np, 'UniformOutput', false)];
        righe = cell(numel(nomi), np + 1);
        for r = 1:numel(nomi)
            righe{r, 1} = nomi{r};
            for q = 1:np
                righe{r, q + 1} = passi(q).(campi{r});
            end
        end
        ro_tab(intest, righe);
        ro_risultati('riga', 'Passi:'); ro_risultati('tab', intest, righe);
    else
        intest = [{''}, nomi];
        righe = cell(np, numel(nomi) + 1);
        for q = 1:np
            righe{q, 1} = etichetta(passi, q, ottimo);
            for r = 1:numel(nomi)
                righe{q, r + 1} = passi(q).(campi{r});
            end
        end
        ro_tab(intest, righe);
        ro_risultati('riga', 'Passi:'); ro_risultati('tab', intest, righe);
    end
    if opz.maxflow
        fprintf('(flusso massimo: costo = -v, cioe'' v = -costo)\n');
    end
end

if ~opz.silenzioso
    if ottimo
        tit = 'SOLUZIONE: flusso OTTIMO';
    else
        tit = sprintf('SOLUZIONE: flusso dopo %d passo/i (NON ancora ottimo)', p);
    end
    pd = [{sprintf('T = %s   U = %s', insieme(archi, st == 1), insieme(archi, st == 2)), ...
           sprintf('pi = %s', vecp(pi_))}, piede_costo(c' * x, x, opz)];
    ro_flusso(tit, archi, x, u, st, pd, bm(opz));
end
R = struct('x', x, 'pi', pi_, 'T', archi(st == 1, :), 'U', archi(st == 2, :), ...
    'costo', c' * x, 'ottimo', ottimo, 'ammissibile', true, 'passi', passi);
if strcmpi(opz.obiettivo, 'max')
    R.costo = -R.costo;
    stampa(opz, '\n(Problema di massimo: valore della funzione obiettivo = %s)\n', ro_num(R.costo));
end
end

% =====================================================================
function k = idx(archi, a)
k = find(archi(:, 1) == a(1) & archi(:, 2) == a(2));
if isempty(k)
    error('Arco (%d,%d) non presente nella rete.', a(1), a(2));
end
end

function s = nx(archi, k)
if max(archi(k, :)) < 10
    s = sprintf('x%d%d', archi(k, 1), archi(k, 2));
else
    s = sprintf('x(%d,%d)', archi(k, 1), archi(k, 2));
end
end

function s = arco(archi, k)
s = sprintf('(%d,%d)', archi(k, 1), archi(k, 2));
end

function s = insieme(archi, mask)
ks = find(mask)';
if isempty(ks)
    s = '{}';
    return
end
parti = arrayfun(@(k) arco(archi, k), ks, 'UniformOutput', false);
s = strjoin(parti, ' ');
end

function s = vec(v, opz)
parti = arrayfun(@(t) ro_num(t, opz.bigM), v(:)', 'UniformOutput', false);
if opz.maxflow
    s = ['(', strjoin(parti(1:end-1), ', '), ' | ', parti{end}, ')'];
else
    s = ['(', strjoin(parti, ', '), ')'];
end
end

function s = etichetta(passi, q, ottimo)
if ~strcmp(passi(q).k, '-')
    s = sprintf('passo %d', q);
elseif ottimo
    s = 'base ottima';
else
    s = 'base finale';
end
end

function s = vecp(v)
s = ['(', strjoin(arrayfun(@(t) ro_num(t), v(:)', 'UniformOutput', false), ', '), ')'];
end

function s = sino(t)
if t, s = 'SI'; else, s = 'NO'; end
end

function pd = piede_costo(costo, x, opz)
if opz.maxflow
    pd = {sprintf('costo c''x = %s, cioe'' valore del flusso v = x_ts = %s', ro_num(costo, opz.bigM), ro_num(x(end), opz.bigM))};
elseif strcmpi(opz.obiettivo, 'max')
    pd = {sprintf('problema di MASSIMO: valore c''x = %s (con i costi -c: %s)', ro_num(-costo, opz.bigM), ro_num(costo, opz.bigM))};
else
    pd = {sprintf('costo c''x = %s', ro_num(costo, opz.bigM))};
end
end

function M = bm(opz)
if isinf(opz.bigM), M = []; else, M = opz.bigM; end
end

function stampa(opz, varargin)
if ~opz.silenzioso
    fprintf(varargin{:});
end
end

function stampa_s(opz, stile, varargin)
if ~opz.silenzioso
    ro_stile(stile, varargin{:});
end
end

function ok = e_albero(A, n)
% n-1 archi senza cicli (union-find)
padre = 1:n;
ok = true;
for k = 1:size(A, 1)
    r1 = radice(padre, A(k, 1)); r2 = radice(padre, A(k, 2));
    if r1 == r2
        ok = false; return
    end
    padre(r1) = r2;
end
end

function r = radice(padre, i)
r = i;
while padre(r) ~= r
    r = padre(r);
end
end

function stampa_dati(archi, c, u, b, opz)
m = size(archi, 1);
righe = cell(3, m + 1);
righe{1, 1} = 'Arco'; righe{2, 1} = 'Costo'; righe{3, 1} = 'Capacita''';
for k = 1:m
    righe{1, k + 1} = arco(archi, k);
    righe{2, k + 1} = ro_num(c(k));
    righe{3, k + 1} = ro_num(u(k), opz.bigM);
end
ro_tab({}, righe);
fprintf('Bilanci b = %s\n', ['(', strjoin(arrayfun(@(t) ro_num(t), b(:)', 'UniformOutput', false), ', '), ')']);
end

% ---------------------------------------------------------------------
function x = flusso_base(archi, u, b, st, n, opz)
m = size(archi, 1);
x = zeros(m, 1);
x(st == 2) = u(st == 2);
noto = st ~= 1;               % flussi gia' noti: L (0) e U (u)
stampa(opz, '\nFlusso di base (visita per foglie): x_L = 0');
if any(st == 2)
    stampa(opz, ', x_U = u_U (');
    ks = find(st == 2)';
    stampa(opz, '%s', strjoin(arrayfun(@(k) sprintf('%s = %s', nx(archi, k), ro_num(u(k), opz.bigM)), ks, 'UniformOutput', false), ', '));
    stampa(opz, ')');
end
stampa(opz, '\n');
rimasti = find(st == 1)';
attivi = true(1, n);
righe = {};
while ~isempty(rimasti)
    grado = zeros(1, n);
    for k = rimasti
        grado(archi(k, 1)) = grado(archi(k, 1)) + 1;
        grado(archi(k, 2)) = grado(archi(k, 2)) + 1;
    end
    foglie = find(grado == 1);
    v = foglie(1);
    ka = rimasti(archi(rimasti, 1) == v | archi(rimasti, 2) == v);
    % bilancio del nodo v: entrante - uscente = b_v
    termini = {};
    noti = 0;
    for k = 1:m
        if archi(k, 2) == v, sg = 1; elseif archi(k, 1) == v, sg = -1; else, continue; end
        if k == ka
            if sg > 0, termini{end+1} = ['+ ', nx(archi, k)]; else, termini{end+1} = ['- ', nx(archi, k)]; end %#ok<AGROW>
        elseif noto(k) && x(k) ~= 0
            noti = noti + sg * x(k);
            if sg > 0, termini{end+1} = ['+ ', ro_num(x(k), opz.bigM)]; else, termini{end+1} = ['- ', ro_num(x(k), opz.bigM)]; end %#ok<AGROW>
        end
    end
    if archi(ka, 2) == v
        val = b(v) - noti;
    else
        val = noti - b(v);
    end
    x(ka) = val;
    noto(ka) = true;
    expr = strjoin(termini, ' ');
    if strncmp(expr, '+ ', 2), expr = expr(3:end); end
    righe(end+1, :) = {sprintf('%d', v), sprintf('%s = %s', expr, ro_num(b(v))), sprintf('%s = %s', nx(archi, ka), ro_num(val, opz.bigM))}; %#ok<AGROW>
    rimasti(rimasti == ka) = [];
    attivi(v) = false;
end
if ~opz.silenzioso
    ro_tab({'Nodo (foglia)', 'Bilancio (entrante - uscente = b_i)', 'Arco di T'}, righe);
end
% controllo sull'ultimo nodo
w = find(attivi, 1);
if ~isempty(w)
    bil = sum(x(archi(:, 2) == w)) - sum(x(archi(:, 1) == w));
    stampa(opz, 'Nodo %d (ultimo): entrante - uscente = %s = b_%d = %s\n', w, ro_num(bil, opz.bigM), w, ro_num(b(w)));
end
stampa(opz, 'x = %s\n', vec(x, opz));
end

% ---------------------------------------------------------------------
function [pi_, righe] = potenziali(archi, c, st, n, opz)
pi_ = nan(n, 1);
r = opz.radice;
pi_(r) = 0;
coda = r;
righe = {};
Tk = find(st == 1)';
while ~isempty(coda)
    i = coda(1); coda(1) = [];
    for k = Tk
        if archi(k, 1) == i && isnan(pi_(archi(k, 2)))
            j = archi(k, 2);
            pi_(j) = pi_(i) + c(k);
            righe(end+1, :) = {arco(archi, k), 'concorde', sprintf('pi%d = pi%d + %s = %s', j, i, pn(c(k)), ro_num(pi_(j)))}; %#ok<AGROW>
            coda(end+1) = j; %#ok<AGROW>
        elseif archi(k, 2) == i && isnan(pi_(archi(k, 1)))
            j = archi(k, 1);
            pi_(j) = pi_(i) - c(k);
            righe(end+1, :) = {arco(archi, k), 'discorde', sprintf('pi%d = pi%d - %s = %s', j, i, pn(c(k)), ro_num(pi_(j)))}; %#ok<AGROW>
            coda(end+1) = j; %#ok<AGROW>
        end
    end
end
if ~opz.silenzioso
    ro_stile('passo', '\nPotenziali (visita anticipata, pi%d = 0):\n', r);
    ro_tab({'Arco di T', 'verso di percorrenza', 'Potenziale'}, righe);
    fprintf('pi = %s\n', ['(', strjoin(arrayfun(@(t) ro_num(t), pi_', 'UniformOutput', false), ', '), ')']);
end
end

function s = pn(v)
% numero tra parentesi se negativo
if v < 0
    s = ['(', ro_num(v), ')'];
else
    s = ro_num(v);
end
end

% ---------------------------------------------------------------------
function [viol, degpi] = tab_bellman(archi, c, st, pi_, opz)
m = size(archi, 1);
righe = {};
viol = [];
degpi = false;
for k = 1:m
    if st(k) == 1, continue; end
    i = archi(k, 1); j = archi(k, 2);
    cp = c(k) + pi_(i) - pi_(j);
    if st(k) == 0
        ins = 'L';
        ok = cp >= 0;
    else
        ins = 'U';
        ok = cp <= 0;
    end
    if cp == 0, degpi = true; end
    if ok
        esito = 'ok';
        if cp == 0, esito = 'ok (c^pi = 0)'; end
    else
        esito = 'VIOLATA';
        viol(end+1) = k; %#ok<AGROW>
    end
    righe(end+1, :) = {arco(archi, k), ins, sprintf('%s + %s - %s = %s', ro_num(c(k)), pn(pi_(i)), pn(pi_(j)), ro_num(cp)), esito}; %#ok<AGROW>
end
if ~opz.silenzioso
    ro_stile('passo', '\nBellman (c^pi >= 0 su L, <= 0 su U):\n');
    ro_tab({'Arco', 'Insieme', 'c^pi_ij', 'Bellman'}, righe);
    if degpi
        fprintf('Potenziale DEGENERE (c^pi = 0 fuori da T).\n');
    else
        fprintf('Potenziale NON degenere.\n');
    end
    if isempty(viol)
        fprintf('Potenziale AMMISSIBILE.\n');
    else
        fprintf('Potenziale NON ammissibile: Bellman violata su %s.\n', strjoin(arrayfun(@(k) arco(archi, k), viol, 'UniformOutput', false), ' '));
    end
end
end

function spiega_ottimo(degx, viol, opz)
if isempty(viol)
    ro_stile('risultato', 'Flusso e potenziale ammissibili: OTTIMO.\n');
elseif ~degx
    ro_stile('risultato', 'Flusso non degenere e Bellman violata: NON ottimo.\n');
else
    fprintf('Flusso degenere: Bellman violata non basta, "Ottimo" viene dal confronto con il costo ottimo.\n');
end
end

function ott = ottimo_da_confronto(archi, c, u, b, st, n, costo, opz)
o2 = opz; o2.silenzioso = true; o2.unicita = false; o2.correggi = false; o2.obiettivo = 'min';
o2.maxflow = true;  % evita il riordino degli archi (gia' ordinati)
Tm = archi(st == 1, :); Um = archi(st == 2, :);
try
    R2 = reti_simplesso(archi, c, u, b, Tm, Um, 200, o2);
    if ~isfield(R2, 'ottimo') || ~R2.ottimo
        ott = '? (simplesso interno senza ottimo)';
    elseif abs(R2.costo - costo) < 1e-9
        ott = 'SI';
    else
        ott = sprintf('NO (ottimo = %s)', ro_num(R2.costo, opz.bigM));
    end
catch
    ott = '?';
end
end

% ---------------------------------------------------------------------
function [nodi, ks, versi] = cammino_albero(archi, st, n, da, a)
% cammino nell'albero da 'da' ad 'a': nodi, archi e verso (+1 se percorso nel suo verso)
Tk = find(st == 1)';
prec = zeros(1, n); arcp = zeros(1, n); vis = false(1, n);
vis(da) = true; coda = da;
while ~isempty(coda)
    i = coda(1); coda(1) = [];
    for k = Tk
        if archi(k, 1) == i, j = archi(k, 2); elseif archi(k, 2) == i, j = archi(k, 1); else, continue; end
        if ~vis(j)
            vis(j) = true; prec(j) = i; arcp(j) = k; coda(end+1) = j; %#ok<AGROW>
        end
    end
end
nodi = a; ks = []; versi = [];
j = a;
while j ~= da
    i = prec(j); k = arcp(j);
    nodi = [i, nodi]; %#ok<AGROW>
    ks = [k, ks]; %#ok<AGROW>
    versi = [(archi(k, 1) == i) * 2 - 1, versi]; %#ok<AGROW>
    j = i;
end
end

function [Cp, Cm, nodi] = ciclo(archi, st, n, k)
p = archi(k, 1); q = archi(k, 2);
if st(k) == 0
    % concorde a k: p -> q e poi da q a p nell'albero
    [nn, ks, vv] = cammino_albero(archi, st, n, q, p);
    nodi = [p, nn];
    Cp = k; Cm = [];
else
    % discorde a k: q -> p e poi da p a q nell'albero
    [nn, ks, vv] = cammino_albero(archi, st, n, p, q);
    nodi = [q, nn];
    Cp = []; Cm = k;
end
Cp = [Cp, ks(vv > 0)];
Cm = [Cm, ks(vv < 0)];
end

function [st, x, info] = un_passo(archi, c, u, st, x, cpi, viol, n, costo, opz)
k = viol(1);
if st(k) == 0
    stampa(opz, 'Entra k = %s (in L, c^pi = %s < 0)\n', arco(archi, k), ro_num(cpi(k)));
    verso = 'concorde';
else
    stampa(opz, 'Entra k = %s (in U, c^pi = %s > 0)\n', arco(archi, k), ro_num(cpi(k)));
    verso = 'discorde';
end
[Cp, Cm, nodi] = ciclo(archi, st, n, k);
stampa(opz, 'Ciclo (verso %s a %s): %s\n', verso, arco(archi, k), strjoin(arrayfun(@(t) sprintf('%d', t), nodi, 'UniformOutput', false), ' -> '));
stampa(opz, 'C+ = {%s}   C- = {%s}\n', strjoin(arrayfun(@(t) arco(archi, t), Cp, 'UniformOutput', false), ', '), ...
    strjoin(arrayfun(@(t) arco(archi, t), Cm, 'UniformOutput', false), ', '));
if isempty(Cp)
    tp = Inf; sp = 'nessun arco concorde';
else
    vals = u(Cp) - x(Cp);
    tp = min(vals);
    sp = strjoin(arrayfun(@(t) sprintf('%s - %s', ro_num(u(t), opz.bigM), ro_num(x(t), opz.bigM)), Cp, 'UniformOutput', false), ', ');
end
if isempty(Cm)
    tm = Inf; sm = 'nessun arco discorde';
else
    tm = min(x(Cm));
    sm = strjoin(arrayfun(@(t) ro_num(x(t), opz.bigM), Cm, 'UniformOutput', false), ', ');
end
stampa(opz, 'theta+ = min{u - x su C+} = min{%s} = %s\n', sp, ro_num(tp, opz.bigM));
stampa(opz, 'theta- = min{x su C-} = min{%s} = %s\n', sm, ro_num(tm, opz.bigM));
th = min(tp, tm);
stampa(opz, 'theta = min{theta+, theta-} = %s\n', ro_num(th, opz.bigM));
if isinf(th)
    stampa(opz, 'theta = +Inf: il problema e'' ILLIMITATO inferiormente (ciclo di costo negativo senza capacita'').\n');
    info = [];
    return
end
if th == 0
    stampa(opz, 'theta = 0: passo DEGENERE (il flusso non cambia, cambia solo la base).\n');
end
bloccati = [Cp(abs(u(Cp) - x(Cp) - th) < 1e-9), Cm(abs(x(Cm) - th) < 1e-9)];
bloccati = sort(unique(bloccati));
h = bloccati(1);
if numel(bloccati) > 1
    stampa(opz, 'Si bloccano insieme %s: esce il primo (ordine lessicografico).\n', strjoin(arrayfun(@(t) arco(archi, t), bloccati, 'UniformOutput', false), ', '));
end
saturo = any(Cp == h);
% aggiornamento flusso
xn = x;
xn(Cp) = xn(Cp) + th;
xn(Cm) = xn(Cm) - th;
if h == k
    if st(k) == 0
        stampa(opz, 'Esce h = k = %s: passa direttamente da L a U (si satura), T non cambia.\n', arco(archi, k));
        st(k) = 2;
    else
        stampa(opz, 'Esce h = k = %s: passa direttamente da U a L (si svuota), T non cambia.\n', arco(archi, k));
        st(k) = 0;
    end
else
    if saturo
        stampa(opz, 'Esce h = %s: saturo, va in U\n', arco(archi, h));
        st(h) = 2;
    else
        stampa(opz, 'Esce h = %s: vuoto, va in L\n', arco(archi, h));
        st(h) = 0;
    end
    st(k) = 1;
end
cambi = unique([Cp, Cm]);
stampa(opz, 'x(theta): %s\n', strjoin(arrayfun(@(t) sprintf('%s = %s %s %s = %s', nx(archi, t), ro_num(x(t), opz.bigM), ...
    segno(any(Cp == t)), ro_num(th, opz.bigM), ro_num(xn(t), opz.bigM)), cambi, 'UniformOutput', false), ', '));
if st(k) == 1 || h == k
    if any(Cp == k)   % k in L
        nuovo = costo + th * cpi(k);
        stampa(opz, 'c''x(theta) = c''x + theta*c^pi_k = %s + %s*(%s) = %s\n', ...
            ro_num(costo, opz.bigM), ro_num(th, opz.bigM), ro_num(cpi(k)), ro_num(nuovo, opz.bigM));
    else
        nuovo = costo - th * cpi(k);
        stampa(opz, 'c''x(theta) = c''x - theta*c^pi_k = %s - %s*%s = %s\n', ...
            ro_num(costo, opz.bigM), ro_num(th, opz.bigM), pn(cpi(k)), ro_num(nuovo, opz.bigM));
    end
end
x = xn;
info = struct('k', arco(archi, k), 'tp', ro_num(tp, opz.bigM), 'tm', ro_num(tm, opz.bigM), 'h', arco(archi, h));
end

function s = segno(pos)
if pos, s = '+'; else, s = '-'; end
end

% ---------------------------------------------------------------------
function st2 = correggi_base(archi, u, b, st, n, opz)
stampa(opz, '\nProvo a rendere ammissibile la base spostando UN arco fuori da T tra L e U:\n');
righe = {};
buoni = [];
for k = find(st ~= 1)'
    s2 = st;
    if st(k) == 2, s2(k) = 0; mossa = 'U -> L'; else, s2(k) = 2; mossa = 'L -> U'; end
    o2 = opz; o2.silenzioso = true;
    x2 = flusso_base(archi, u, b, s2, n, o2);
    ok = all(x2 >= -1e-9) && all(x2 <= u + 1e-9);
    if ok
        esito = 'AMMISSIBILE';
        buoni(end+1) = k; %#ok<AGROW>
    else
        cattivi = find(x2 < -1e-9 | x2 > u + 1e-9)';
        esito = ['no: ', strjoin(arrayfun(@(t) sprintf('%s = %s', nx(archi, t), ro_num(x2(t), opz.bigM)), cattivi, 'UniformOutput', false), ', ')];
    end
    righe(end+1, :) = {arco(archi, k), mossa, esito}; %#ok<AGROW>
end
if ~opz.silenzioso
    ro_tab({'Arco', 'Spostamento', 'Esito'}, righe);
end
if isempty(buoni)
    stampa(opz, 'Nessuno spostamento singolo rende ammissibile la base.\n');
    st2 = [];
else
    k = buoni(1);
    st2 = st;
    if st(k) == 2, st2(k) = 0; else, st2(k) = 2; end
    if numel(buoni) == 1
        stampa(opz, 'Unica correzione possibile: sposto %s. Proseguo da questa base.\n', arco(archi, k));
    else
        stampa(opz, 'Correzioni possibili: %s. Proseguo con la prima.\n', strjoin(arrayfun(@(t) arco(archi, t), buoni, 'UniformOutput', false), ', '));
    end
end
end

% ---------------------------------------------------------------------
function unicita(archi, c, u, st, x, cpi, n, opz)
ro_stile('passo', '\nIl flusso ottimo e'' unico?\n');
zeri = find(st ~= 1 & abs(cpi) < 1e-9)';
if isempty(zeri)
    ro_stile('risultato', 'Nessun arco fuori da T ha c^pi = 0 (potenziale ottimo non degenere): il flusso ottimo e'' UNICO.\n');
    return
end
trovato = false;
for k = zeri
    [Cp, Cm, nodi] = ciclo(archi, st, n, k);
    tp = min([Inf; u(Cp) - x(Cp)]); tm = min([Inf; x(Cm)]);
    th = min(tp, tm);
    fprintf('Arco %s con c^pi = 0: ciclo %s, theta = %s', arco(archi, k), ...
        strjoin(arrayfun(@(t) sprintf('%d', t), nodi, 'UniformOutput', false), ' -> '), ro_num(th, opz.bigM));
    if th > 0 && ~isinf(th)
        x2 = x; x2(Cp) = x2(Cp) + th; x2(Cm) = x2(Cm) - th;
        fprintf(' > 0\n  -> altro flusso OTTIMO (stesso costo %s): x'' = %s\n', ro_num(c' * x2, opz.bigM), vec(x2, opz));
        fprintf('  (e ogni combinazione convessa di x e x'' e'' ottima)\n');
        trovato = true;
    else
        fprintf(' (passo degenere, non cambia il flusso)\n');
    end
end
if ~trovato
    ro_stile('risultato', 'Gli archi con c^pi = 0 danno solo passi degeneri: da questa base non si trova un altro flusso ottimo.\n');
end
end
