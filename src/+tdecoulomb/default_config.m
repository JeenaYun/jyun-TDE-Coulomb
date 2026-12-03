function cfg = default_config(rootDir)
%DEFAULT_CONFIG Return all supported TDE-Coulomb controls.

if nargin < 1 || strlength(string(rootDir)) == 0
    packageDir = fileparts(mfilename("fullpath"));
    rootDir = fileparts(fileparts(packageDir));
end

cfg.input.sourceFile = "";
cfg.input.receiverFile = "";

cfg.units.sourceLength = "m";
cfg.units.receiverLength = "m";
cfg.units.sourceSlip = "m";
cfg.units.outputStress = "MPa";

cfg.physics.shearModulusPa = 30e9;
cfg.physics.poissonRatio = 0.25;
cfg.physics.friction = 0.4;
cfg.physics.skempton = 0;
cfg.physics.effectiveFriction = [];

cfg.receiver.rakeDegrees = [];
cfg.receiver.fallbackRakeDegrees = 0;
cfg.receiver.normalSign = -1;
cfg.receiver.samplesAlongStrike = 1;
cfg.receiver.samplesDownDip = 1;
cfg.receiver.observationOffset = 0;

cfg.plot.enabled = true;
cfg.plot.visible = true;
cfg.plot.showSourceTriangles = true;
cfg.plot.view = [-35, 25];
cfg.plot.colormap = "turbo";
cfg.plot.symmetricColorLimits = true;
cfg.plot.colorLimits = [];
cfg.plot.faceAlpha = 1;

cfg.logging.enabled = true;
cfg.logging.intervalSecond = 60;

cfg.output.directory = fullfile(rootDir, "results");
cfg.output.baseName = "coulomb_stress";
cfg.output.saveMat = true;
cfg.output.saveCsv = true;
cfg.output.savePng = true;
cfg.output.saveFig = true;
end
