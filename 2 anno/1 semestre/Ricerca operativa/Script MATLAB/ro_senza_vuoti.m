function o = ro_senza_vuoti(o)
%RO_SENZA_VUOTI  Toglie da una struct i campi lasciati vuoti ([]), cosi'
%   le funzioni usano il loro valore di default per quei campi.
k = fieldnames(o);
for i = 1:numel(k)
    if isempty(o.(k{i})), o = rmfield(o, k{i}); end
end
end
