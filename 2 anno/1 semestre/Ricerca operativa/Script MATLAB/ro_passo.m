function [ts, testo] = ro_passo(phi, t, tmax, obiettivo)
%RO_PASSO  Passo ottimo lungo una direzione: minimizza (o massimizza)
%   phi(t) su [0, tmax] (tmax puo' essere Inf). Restituisce il passo esatto
%   (simbolico) e una riga di spiegazione.

phi = expand(phi);
dphi = diff(phi, t);
cand = sym(0);
r = ro_solve(dphi == 0, t);
if ~isempty(symvar(dphi)) || ~isempty(r)
    for k = 1:numel(r)
        v = double(r(k));
        if v > 1e-12 && (isinf(double(tmax)) || v < double(tmax) - 1e-12)
            cand(end+1) = r(k); %#ok<AGROW>
        end
    end
end
if ~isinf(double(tmax))
    cand(end+1) = tmax;
end
vals = zeros(1, numel(cand));
for k = 1:numel(cand)
    vals(k) = double(subs(phi, t, cand(k)));
end
if strcmpi(obiettivo, 'max')
    [best, kb] = max(vals);
    verso = 'massimo';
else
    [best, kb] = min(vals);
    verso = 'minimo';
end
ts = cand(kb);
testo = sprintf('phi(t) = %s, phi''(t) = %s', ro_sym2str(phi), ro_sym2str(expand(dphi)));
if numel(r) > 0
    testo = [testo, sprintf(' = 0 per t = %s', strjoin(arrayfun(@(k) ro_sym2str(r(k)), 1:numel(r), 'UniformOutput', false), ', '))];
end
testo = [testo, sprintf('. Candidati in [0, %s]: ', ro_sym2str(tmax))];
testo = [testo, strjoin(arrayfun(@(k) sprintf('phi(%s) = %s', ro_sym2str(cand(k)), ro_sym2str(simplify(subs(phi, t, cand(k))))), 1:numel(cand), 'UniformOutput', false), ', ')];
testo = [testo, sprintf(' -> %s in t = %s', verso, ro_sym2str(ts))];
if isinf(double(tmax))
    % controllo illimitatezza
    big = double(max([double(cand), 1])) * 1e3 + 1e3;
    vb = double(subs(phi, t, big));
    if (strcmpi(obiettivo, 'max') && vb > best + 1e-9) || (~strcmpi(obiettivo, 'max') && vb < best - 1e-9)
        ts = sym(inf);
        testo = [testo, '. ATTENZIONE: phi non e'' limitata su [0, +Inf): problema illimitato lungo d'];
    end
end
end
