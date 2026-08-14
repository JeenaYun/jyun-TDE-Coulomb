function run_tests()
%RUN_TESTS Analytical, geometry, solver-linearity, and end-to-end checks.

testDir = fileparts(mfilename("fullpath"));
rootDir = fileparts(testDir);
run(fullfile(rootDir, "startup.m"));
addpath(fullfile(rootDir, "config"));

test_geometry();
test_resolution();
test_tde_linearity(rootDir);
test_end_to_end(rootDir);
fprintf("All TDE-Coulomb validation tests passed.\n");
end

function test_geometry()
receiver.segmentId = 1;
receiver.patchId = 1;
receiver.patchesInLayer = 1;
receiver.reference = [0, 0, -1];
receiver.length = 2;
receiver.width = 4;
receiver.strikeDegrees = 0;
receiver.dipDegrees = 90;
receiver.topography = 0;
receiver.strikeSlip = 1;
receiver.dipSlip = 0;

cfg.rakeDegrees = [];
cfg.fallbackRakeDegrees = 0;
cfg.normalSign = -1;
cfg.samplesAlongStrike = 1;
cfg.samplesDownDip = 1;
cfg.observationOffset = 0;
g = tdecoulomb.receiver_geometry(receiver, cfg, 1);

assert(max(abs(g.centers - [0, 1, -3])) < 1e-12);
assert(max(abs(g.normalVector - [1, 0, 0])) < 1e-12);
assert(max(abs(g.rakeVector - [0, 1, 0])) < 1e-12);
end

function test_resolution()
% For normal=east and rake=north: normal=Sxx, shear=Sxy.
stress = [3, 5, 7, 2, 0, 0] .* 1e6;
r = tdecoulomb.resolve_stress(stress, [1, 0, 0], [0, 1, 0], 0.4);
assert(abs(r.normal - 3e6) < 1e-8);
assert(abs(r.shear - 2e6) < 1e-8);
assert(abs(r.coulomb - 3.2e6) < 1e-8);
end

function test_tde_linearity(rootDir)
cfg = example_config();
cfg.receiver.samplesAlongStrike = 1;
cfg.receiver.samplesDownDip = 1;
source = tdecoulomb.read_triangular_source(cfg.input.sourceFile);
receiver = tdecoulomb.read_receiver_model(cfg.input.receiverFile);

base = tdecoulomb.compute(source, receiver, tdecoulomb.validate_config(cfg));
twice = source;
twice.strikeSlip = 2 .* source.strikeSlip;
twice.dipSlip = 2 .* source.dipSlip;
twice.tensileSlip = 2 .* source.tensileSlip;
scaled = tdecoulomb.compute(twice, receiver, tdecoulomb.validate_config(cfg));

denominator = max(1, max(abs(2 .* base.stressTensorPa), [], "all"));
relativeError = max(abs(scaled.stressTensorPa - 2 .* base.stressTensorPa), ...
    [], "all") / denominator;
assert(relativeError < 5e-11, "TDE stress did not scale linearly with slip.");
assert(all(isfinite(base.coulombStressPa)));

zero = source;
zero.strikeSlip(:) = 0;
zero.dipSlip(:) = 0;
zero.tensileSlip(:) = 0;
zeroResult = tdecoulomb.compute(zero, receiver, tdecoulomb.validate_config(cfg));
assert(max(abs(zeroResult.stressTensorPa), [], "all") < 1e-12);

assert(exist(fullfile(rootDir, "external", "TDE_Greens", ...
    "TDstressHS.m"), "file") == 2);
end

function test_end_to_end(rootDir)
cfg = example_config();
cfg.plot.visible = false;
cfg.output.directory = fullfile(rootDir, "results", "test");
cfg.output.baseName = "validation";
cfg.output.saveFig = false;
results = tdecoulomb.run(cfg);
assert(height(results.table) == 12);
assert(exist(fullfile(cfg.output.directory, "validation.mat"), "file") == 2);
assert(exist(fullfile(cfg.output.directory, "validation.csv"), "file") == 2);
assert(exist(fullfile(cfg.output.directory, "validation.png"), "file") == 2);
if isfield(results, "figure") && isgraphics(results.figure)
    close(results.figure);
end
end
