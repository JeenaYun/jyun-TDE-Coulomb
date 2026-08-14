function cfg = example_config()
%EXAMPLE_CONFIG User-editable controls for the bundled synthetic example.

rootDir = fileparts(fileparts(mfilename("fullpath")));
startupFile = fullfile(rootDir, "startup.m");
if exist(startupFile, "file") ~= 2
    error("tdecoulomb:MissingStartup", "Cannot find %s.", startupFile);
end
run(startupFile);

cfg = tdecoulomb.default_config(rootDir);

% Input files. Coordinates are East, North, Up.
cfg.input.sourceFile = fullfile(rootDir, "examples", "data", ...
    "synthetic_triangular_source.txt");
cfg.input.receiverFile = fullfile(rootDir, "examples", "data", ...
    "synthetic_receiver_model.txt");

% Unit conversion. Every geometric quantity is converted to metres before
% calling TDstressHS. Source slip is converted independently.
cfg.units.sourceLength = "km";
cfg.units.receiverLength = "km";
cfg.units.sourceSlip = "m";
cfg.units.outputStress = "MPa";

% Elastic and Coulomb parameters.
cfg.physics.shearModulusPa = 30e9;
cfg.physics.poissonRatio = 0.25;
cfg.physics.friction = 0.40;
cfg.physics.skempton = 0.00; % mu_effective = friction*(1-Skempton)

% Receiver controls. With rakeDegrees=[], rake is atan2(dip-slip,
% strike-slip) from receiver columns 12-13. Both zero uses fallback rake.
cfg.receiver.rakeDegrees = [];
cfg.receiver.fallbackRakeDegrees = 0;
cfg.receiver.normalSign = -1; % -1 gives the upward normal for right-hand dip
cfg.receiver.samplesAlongStrike = 2;
cfg.receiver.samplesDownDip = 2;
cfg.receiver.observationOffset = 0; % in receiverLength units, along normal

% Plot and output controls.
cfg.plot.visible = true;
cfg.plot.showSourceTriangles = true;
cfg.plot.view = [-38, 24];
cfg.plot.colormap = "turbo";
cfg.plot.symmetricColorLimits = true;
cfg.plot.colorLimits = []; % [] means automatic; scalar or [min max]
cfg.plot.faceAlpha = 0.96;

cfg.output.directory = fullfile(rootDir, "results", "synthetic");
cfg.output.baseName = "synthetic_coulomb";
cfg.output.saveMat = true;
cfg.output.saveCsv = true;
cfg.output.savePng = true;
cfg.output.saveFig = true;
end
