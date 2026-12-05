function s = ro_num(v, bigM)
%RO_NUM  Numero -> stringa (intero, frazione, +Inf, M).
%   s = ro_num(v)          v numero (double) o sym scalare
%   s = ro_num(v, bigM)    i valori >= bigM/2 sono scritti con M (flusso massimo)

if nargin < 2
    bigM = Inf;
end
if isa(v, 'sym')
    s = ro_sym2str(v);
    return
end
if isinf(v)
    if v > 0
        s = '+Inf';
    else
        s = '-Inf';
    end
elseif ~isinf(bigM) && abs(v) >= bigM / 2
    r = v - bigM;
    if r == 0
        s = 'M';
    elseif r > 0
        s = sprintf('M+%s', ro_num(r));
    else
        s = sprintf('M-%s', ro_num(-r));
    end
elseif abs(v - round(v)) < 1e-9
    s = sprintf('%d', round(v));
else
    s = strtrim(rats(v));
end
end
