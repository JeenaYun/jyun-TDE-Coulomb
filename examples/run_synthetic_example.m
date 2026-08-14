%RUN_SYNTHETIC_EXAMPLE Calculate and plot stress on rectangular receivers.
exampleDir = fileparts(mfilename("fullpath"));
rootDir = fileparts(exampleDir);
run(fullfile(rootDir, "startup.m"));
addpath(fullfile(rootDir, "config"));

cfg = example_config();
if ~usejava("desktop")
    cfg.plot.visible = false;
end

results = tdecoulomb.run(cfg); %#ok<NASGU>
fprintf("Synthetic example complete. Results: %s\n", cfg.output.directory);
