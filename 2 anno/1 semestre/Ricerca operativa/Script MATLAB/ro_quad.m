function e = ro_quad(C, vars)
%RO_QUAD  Costruisce funzioni quadratiche in due variabili dai coefficienti.
%   e = ro_quad(C, [x1 x2])
%   Ogni riga di C ha 6 coefficienti, nell'ordine
%        x1^2   x1*x2   x2^2   x1   x2   costante
%   e diventa  C1*x1^2 + C2*x1*x2 + C3*x2^2 + C4*x1 + C5*x2 + C6.
%   Restituisce un vettore colonna simbolico (una funzione per riga).
%   C = [] restituisce [] (nessun vincolo). Le frazioni (1/2, -3/4) vengono
%   rese esatte; una radice va scritta come sqrt(sym(2)), non sqrt(2).

if isempty(C), e = []; return; end
if size(C, 2) ~= 6
    error('ro_quad: ogni riga deve avere 6 coefficienti [x1^2 x1*x2 x2^2 x1 x2 costante], ne ha %d.', size(C, 2));
end
x1 = vars(1); x2 = vars(2);
mon = [x1^2; x1*x2; x2^2; x1; x2; sym(1)];
Cs = ro_sym(C);
e = sym(zeros(size(C, 1), 1));
for i = 1:size(C, 1)
    e(i) = expand(sum(Cs(i, :).' .* mon));
end
end
