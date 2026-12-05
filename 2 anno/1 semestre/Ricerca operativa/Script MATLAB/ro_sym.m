function S = ro_sym(v)
%RO_SYM  Converte numeri (anche frazioni come 5/3) in simbolici esatti.
%   S = ro_sym(v): ogni elemento diventa una frazione esatta (via rat).
%   Se v e' gia' simbolico lo restituisce invariato.

if isa(v, 'sym')
    S = v;
    return
end
S = sym(zeros(size(v)));
for k = 1:numel(v)
    if isinf(v(k))
        S(k) = sym(inf) * sign(v(k));
    else
        [N, D] = rat(v(k), 1e-12 * max(1, abs(v(k))));
        if D > 1e5
            error(['ro_sym: il valore %.10g non e'' una frazione: se e'' una radice scrivilo in forma ' ...
                   'esatta, per esempio sqrt(sym(2)) invece di sqrt(2) (oppure sym(''sqrt(2)'')).'], v(k));
        end
        S(k) = sym(N) / sym(D);
    end
end
end
