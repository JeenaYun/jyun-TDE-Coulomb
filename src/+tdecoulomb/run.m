function results = run(cfg)
%RUN Execute the complete source-to-receiver Coulomb-stress workflow.

cfg = tdecoulomb.validate_config(cfg);
source = tdecoulomb.read_triangular_source(cfg.input.sourceFile);
receiver = tdecoulomb.read_receiver_model(cfg.input.receiverFile);
results = tdecoulomb.compute(source, receiver, cfg);

if ~exist(cfg.output.directory, "dir")
    mkdir(cfg.output.directory);
end

if cfg.output.saveMat
    save(fullfile(cfg.output.directory, cfg.output.baseName + ".mat"), ...
        "results", "source", "receiver", "cfg");
end

if cfg.output.saveCsv
    writetable(results.table, fullfile(cfg.output.directory, ...
        cfg.output.baseName + ".csv"));
end

if cfg.plot.enabled
    fig = tdecoulomb.plot_results(results, source, cfg);
    if cfg.output.savePng
        exportgraphics(fig, fullfile(cfg.output.directory, ...
            cfg.output.baseName + ".png"), "Resolution", 220);
    end
    if cfg.output.saveFig
        savefig(fig, fullfile(cfg.output.directory, cfg.output.baseName + ".fig"));
    end
    results.figure = fig;
end
end
