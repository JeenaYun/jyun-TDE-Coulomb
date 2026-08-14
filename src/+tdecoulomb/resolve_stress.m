function resolved = resolve_stress(stress, normalVector, rakeVector, effectiveFriction)
%RESOLVE_STRESS Resolve ENU tensor components onto receiver planes.
% Stress columns are [Sxx Syy Szz Sxy Sxz Syz]. Normal stress is positive
% in tension/unclamping. Shear is positive in the prescribed rake direction.

n = size(stress, 1);
if size(normalVector, 1) ~= n || size(rakeVector, 1) ~= n
    error("tdecoulomb:ResolveSizeMismatch", ...
        "Stress, normal, and rake vectors must have the same row count.");
end

traction = [ ...
    stress(:, 1) .* normalVector(:, 1) + stress(:, 4) .* normalVector(:, 2) + stress(:, 5) .* normalVector(:, 3), ...
    stress(:, 4) .* normalVector(:, 1) + stress(:, 2) .* normalVector(:, 2) + stress(:, 6) .* normalVector(:, 3), ...
    stress(:, 5) .* normalVector(:, 1) + stress(:, 6) .* normalVector(:, 2) + stress(:, 3) .* normalVector(:, 3)];

resolved.traction = traction;
resolved.normal = sum(normalVector .* traction, 2);
resolved.shear = sum(rakeVector .* traction, 2);
resolved.coulomb = resolved.shear + effectiveFriction .* resolved.normal;
end
