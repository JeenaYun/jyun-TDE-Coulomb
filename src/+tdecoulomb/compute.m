function results = compute(source, receiver, cfg)
%COMPUTE Sum triangular-source stress and resolve it on rectangular patches.

sourceScale = tdecoulomb.unit_factor(cfg.units.sourceLength, "length");
receiverScale = tdecoulomb.unit_factor(cfg.units.receiverLength, "length");
slipScale = tdecoulomb.unit_factor(cfg.units.sourceSlip, "length");
stressScale = tdecoulomb.unit_factor(cfg.units.outputStress, "stress");

geometry = tdecoulomb.receiver_geometry(receiver, cfg.receiver, receiverScale);
points = geometry.samplePoints;
nSample = size(points, 1);
stressAtSamplesPa = zeros(nSample, 6);

nSource = numel(source.id);
calculationTimer = tic;
loggingTimer = tic;

fprintf('(in total %d source triangles)\n', nSource);

for k = 1:nSource
    P1 = source.P1(k, :) .* sourceScale;
    P2 = source.P2(k, :) .* sourceScale;
    P3 = source.P3(k, :) .* sourceScale;
    if any([P1(3), P2(3), P3(3)] > 0)
        error("tdecoulomb:SourceAboveSurface", ...
            "Source triangle %g has Up > 0; TDstressHS requires Z <= 0.", ...
            source.id(k));
    end
    if any(points(:, 3) > 0)
        error("tdecoulomb:ReceiverAboveSurface", ...
            "Receiver sample points must have Up <= 0 for TDstressHS.");
    end

    stressAtSamplesPa = stressAtSamplesPa + TDstressHS( ...
        points(:, 1), points(:, 2), points(:, 3), P1, P2, P3, ...
        source.strikeSlip(k) .* slipScale, ...
        source.dipSlip(k) .* slipScale, ...
        source.tensileSlip(k) .* slipScale, ...
        cfg.physics.shearModulusPa, cfg.physics.lambdaPa);

    if cfg.logging.enabled && (toc(loggingTimer) >= cfg.logging.intervalSecond || k == 1 || k == nSource)
        elapsedSeconds = toc(calculationTimer);
        sourcesPerSecond = k / elapsedSeconds;
        remainingSeconds = (nSource - k) / sourcesPerSecond;

        % fprintf('[%s] Processed source %d/%d, ID %g, %.2f%%, elapsed %.2f h, estimated remaining %.2f h\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'), k, nSource, source.id(k), 100 * k / nSource, elapsedSeconds / 3600, remainingSeconds / 3600);
        timeUnits = {'s', 'm', 'h'};
        timeDivisors = [1, 60, 3600];
        elapsedUnit = 1 + (elapsedSeconds >= 60) + (elapsedSeconds >= 3600);
        remainingUnit = 1 + (remainingSeconds >= 60) + (remainingSeconds >= 3600);
        fprintf('[%s] Processed source %d/%d, ID %g, %.2f%%, elapsed %.2f %s, estimated remaining %.2f %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'), k, nSource, source.id(k), 100 * k / nSource, elapsedSeconds / timeDivisors(elapsedUnit), timeUnits{elapsedUnit}, remainingSeconds / timeDivisors(remainingUnit), timeUnits{remainingUnit});

        loggingTimer = tic;
    end
end

nPatch = numel(receiver.patchId);
stressPa = zeros(nPatch, 6);
for component = 1:6
    stressPa(:, component) = accumarray(geometry.samplePatchIndex, ...
        stressAtSamplesPa(:, component), [nPatch, 1], @mean);
end

resolvedPa = tdecoulomb.resolve_stress(stressPa, geometry.normalVector, ...
    geometry.rakeVector, cfg.physics.effectiveFriction);

stress = stressPa ./ stressScale;
normal = resolvedPa.normal ./ stressScale;
shear = resolvedPa.shear ./ stressScale;
coulomb = resolvedPa.coulomb ./ stressScale;

results.stressTensorPa = stressPa;
results.stressTensor = stress;
results.normalStressPa = resolvedPa.normal;
results.shearStressPa = resolvedPa.shear;
results.coulombStressPa = resolvedPa.coulomb;
results.normalStress = normal;
results.shearStress = shear;
results.coulombStress = coulomb;
results.geometry = geometry;
results.outputStressUnit = string(cfg.units.outputStress);
results.effectiveFriction = cfg.physics.effectiveFriction;

results.table = table(receiver.segmentId, receiver.patchId, ...
    geometry.centers(:, 1) ./ receiverScale, ...
    geometry.centers(:, 2) ./ receiverScale, ...
    geometry.centers(:, 3) ./ receiverScale, ...
    receiver.strikeDegrees, receiver.dipDegrees, geometry.rakeDegrees, ...
    stress(:, 1), stress(:, 2), stress(:, 3), stress(:, 4), stress(:, 5), ...
    stress(:, 6), normal, shear, coulomb, ...
    'VariableNames', {'segment_id', 'patch_id', 'center_east', 'center_north', ...
    'center_up', 'strike_deg', 'dip_deg', 'rake_deg', 'Sxx', 'Syy', 'Szz', ...
    'Sxy', 'Sxz', 'Syz', 'normal_stress', 'shear_stress', 'coulomb_stress'});
end
