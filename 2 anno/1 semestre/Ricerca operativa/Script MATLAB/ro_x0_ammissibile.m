function ok = ro_x0_ammissibile(A, b, x, metodo)
%RO_X0_AMMISSIBILE  Controlla che il punto di partenza stia in P = {A x <= b}.
%   Gradiente proiettato e Frank-Wolfe sono metodi "ammissibili": partono da
%   un punto di P e restano in P. Se x0 non e' in P il metodo non si applica.
Ax = ro_mul(A, x(:));
viol = find(double(Ax - b(:)) > 1e-9)';
ok = isempty(viol);
if ok, return; end
righe = cell(numel(viol), 1);
for t = 1:numel(viol)
    i = viol(t);
    righe{t} = sprintf('(%d)  %s . x0 = %s > %s', i, ro_sym2str(A(i, :)), ro_sym2str(Ax(i)), ro_sym2str(b(i)));
end
ro_stile('avviso', 'x0 = %s NON ammissibile, %s non parte. Vincoli violati:\n%s\n', ...
    ro_sym2str(x(:).'), metodo, strjoin(righe, sprintf('\n')));
end
