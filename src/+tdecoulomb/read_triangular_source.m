function source = read_triangular_source(filename)
%READ_TRIANGULAR_SOURCE Read 13-column triangular source geometry/slip.
% Columns: id, P1(ENU), P2(ENU), P3(ENU), strike-slip, dip-slip, tensile.

data = tdecoulomb.read_numeric_table(filename, 13);
source.id = data(:, 1);
source.P1 = data(:, 2:4);
source.P2 = data(:, 5:7);
source.P3 = data(:, 8:10);
source.strikeSlip = data(:, 11);
source.dipSlip = data(:, 12);
source.tensileSlip = data(:, 13);
source.raw = data;

twiceArea = vecnorm(cross(source.P2 - source.P1, ...
    source.P3 - source.P1, 2), 2, 2);
if any(twiceArea <= 100 * eps(max(twiceArea)))
    error("tdecoulomb:DegenerateSource", ...
        "Every source triangle must have three non-collinear vertices.");
end
end
