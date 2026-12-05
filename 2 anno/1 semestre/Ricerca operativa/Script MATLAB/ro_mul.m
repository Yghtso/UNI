function C = ro_mul(A, B)
%RO_MUL  Prodotto di matrici simboliche calcolato elemento per elemento.
%   Equivale ad A*B; evita un problema di Octave in cui un prodotto 1x1
%   resta una "matrice" e non si converte in numero.

[r, k] = size(A);
[k2, c] = size(B);
if k ~= k2, error('ro_mul: dimensioni incompatibili'); end
C = sym(zeros(r, c));
for i = 1:r
    for j = 1:c
        C(i, j) = simplify(sum(A(i, :).' .* B(:, j)));
    end
end
end
