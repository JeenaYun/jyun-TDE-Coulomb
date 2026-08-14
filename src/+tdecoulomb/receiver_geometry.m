function geometry = receiver_geometry(receiver, receiverCfg, lengthScale)
%RECEIVER_GEOMETRY Build corners, basis vectors, rakes, and sample points.

nPatch = numel(receiver.patchId);
strike = deg2rad(receiver.strikeDegrees);
dip = deg2rad(receiver.dipDegrees);

strikeVector = [sin(strike), cos(strike), zeros(nPatch, 1)];
dipVector = [cos(strike) .* cos(dip), ...
    -sin(strike) .* cos(dip), -sin(dip)];
normalVector = receiverCfg.normalSign .* cross(strikeVector, dipVector, 2);
normalVector = normalVector ./ vecnorm(normalVector, 2, 2);

if isempty(receiverCfg.rakeDegrees)
    rakeDegrees = atan2d(receiver.dipSlip, receiver.strikeSlip);
    noRake = hypot(receiver.strikeSlip, receiver.dipSlip) <= ...
        10 * eps(max(1, max(hypot(receiver.strikeSlip, receiver.dipSlip))));
    rakeDegrees(noRake) = receiverCfg.fallbackRakeDegrees;
else
    rakeDegrees = receiverCfg.rakeDegrees;
    if isscalar(rakeDegrees)
        rakeDegrees = repmat(rakeDegrees, nPatch, 1);
    else
        rakeDegrees = rakeDegrees(:);
    end
    if numel(rakeDegrees) ~= nPatch
        error("tdecoulomb:BadRakeCount", ...
            "rakeDegrees must be empty, scalar, or one value per receiver patch.");
    end
end

rake = deg2rad(rakeDegrees);
rakeVector = cos(rake) .* strikeVector + sin(rake) .* dipVector;

reference = receiver.reference .* lengthScale;
patchLength = receiver.length .* lengthScale;
patchWidth = receiver.width .* lengthScale;
along = patchLength .* strikeVector;
down = patchWidth .* dipVector;

corners = zeros(nPatch, 4, 3);
corners(:, 1, :) = reference;
corners(:, 2, :) = reference + along;
corners(:, 3, :) = reference + along + down;
corners(:, 4, :) = reference + down;
centers = reference + 0.5 .* along + 0.5 .* down;

nStrike = receiverCfg.samplesAlongStrike;
nDip = receiverCfg.samplesDownDip;
nSample = nStrike * nDip;
samplePoints = zeros(nPatch * nSample, 3);
samplePatchIndex = zeros(nPatch * nSample, 1);
offsetM = receiverCfg.observationOffset .* lengthScale;

row = 0;
for p = 1:nPatch
    for j = 1:nDip
        eta = (j - 0.5) / nDip;
        for i = 1:nStrike
            xi = (i - 0.5) / nStrike;
            row = row + 1;
            samplePoints(row, :) = reference(p, :) + ...
                xi .* along(p, :) + eta .* down(p, :) + ...
                offsetM .* normalVector(p, :);
            samplePatchIndex(row) = p;
        end
    end
end

geometry.reference = reference;
geometry.corners = corners;
geometry.centers = centers;
geometry.strikeVector = strikeVector;
geometry.dipVector = dipVector;
geometry.normalVector = normalVector;
geometry.rakeVector = rakeVector;
geometry.rakeDegrees = rakeDegrees;
geometry.samplePoints = samplePoints;
geometry.samplePatchIndex = samplePatchIndex;
geometry.samplesPerPatch = nSample;
end
