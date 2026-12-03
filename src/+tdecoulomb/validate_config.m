function cfg = validate_config(cfg)
%VALIDATE_CONFIG Validate inputs and derive elastic/Coulomb parameters.

mustBeTextScalar(cfg.input.sourceFile);
mustBeTextScalar(cfg.input.receiverFile);
if exist(cfg.input.sourceFile, "file") ~= 2
    error("tdecoulomb:MissingSource", "Source file not found: %s", ...
        cfg.input.sourceFile);
end
if exist(cfg.input.receiverFile, "file") ~= 2
    error("tdecoulomb:MissingReceiver", "Receiver file not found: %s", ...
        cfg.input.receiverFile);
end

mustBePositive(cfg.physics.shearModulusPa);
mustBeGreaterThan(cfg.physics.poissonRatio, -1);
mustBeLessThan(cfg.physics.poissonRatio, 0.5);
mustBeNonnegative(cfg.physics.friction);
mustBeInRange(cfg.physics.skempton, 0, 1);
if isempty(cfg.physics.effectiveFriction)
    cfg.physics.effectiveFriction = cfg.physics.friction * ...
        (1 - cfg.physics.skempton);
else
    mustBeNonnegative(cfg.physics.effectiveFriction);
end

cfg.physics.lambdaPa = 2 * cfg.physics.shearModulusPa * ...
    cfg.physics.poissonRatio / (1 - 2 * cfg.physics.poissonRatio);

mustBeMember(cfg.receiver.normalSign, [-1, 1]);
mustBePositive(cfg.receiver.samplesAlongStrike);
mustBeInteger(cfg.receiver.samplesAlongStrike);
mustBePositive(cfg.receiver.samplesDownDip);
mustBeInteger(cfg.receiver.samplesDownDip);
mustBeNonnegative(cfg.plot.faceAlpha);
mustBeLessThanOrEqual(cfg.plot.faceAlpha, 1);

% Validate logging configuration
if ~isfield(cfg, 'logging')
    cfg.logging.enabled = true;
    cfg.logging.intervalSecond = 60;
end

if ~isfield(cfg.logging, 'enabled')
    cfg.logging.enabled = true;
end

if ~isfield(cfg.logging, 'intervalSecond')
    cfg.logging.intervalSecond = 60;
end
validateattributes(cfg.logging.enabled, {'logical'}, {'scalar'});
validateattributes(cfg.logging.intervalSecond, {'numeric'}, {'scalar', 'real', 'finite', 'positive'});

% Validate unit labels early.
tdecoulomb.unit_factor(cfg.units.sourceLength, "length");
tdecoulomb.unit_factor(cfg.units.receiverLength, "length");
tdecoulomb.unit_factor(cfg.units.sourceSlip, "length");
tdecoulomb.unit_factor(cfg.units.outputStress, "stress");
end
