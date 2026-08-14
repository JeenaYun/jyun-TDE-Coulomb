function fig = plot_results(results, source, cfg)
%PLOT_RESULTS Plot normal, shear, and Coulomb stress on 3-D receivers.

visible = matlab.lang.OnOffSwitchState(cfg.plot.visible);
fig = figure("Color", "w", "Visible", visible, ...
    "Name", "TDE Coulomb stress on rectangular receivers", ...
    "Position", [80, 120, 1450, 480]);
layout = tiledlayout(fig, 1, 3, "TileSpacing", "compact", "Padding", "compact");

values = {results.normalStress, results.shearStress, results.coulombStress};
titles = {"Normal stress change", "Shear stress change", ...
    "Coulomb stress change"};
receiverScale = tdecoulomb.unit_factor(cfg.units.receiverLength, "length");
sourceScale = tdecoulomb.unit_factor(cfg.units.sourceLength, "length");

for panel = 1:3
    ax = nexttile(layout, panel);
    hold(ax, "on");
    corners = results.geometry.corners ./ receiverScale;
    for p = 1:size(corners, 1)
        xyz = squeeze(corners(p, :, :));
        patch(ax, xyz(:, 1), xyz(:, 2), xyz(:, 3), values{panel}(p), ...
            "FaceColor", "flat", "EdgeColor", [0.25, 0.25, 0.25], ...
            "LineWidth", 0.35, "FaceAlpha", cfg.plot.faceAlpha);
    end

    if cfg.plot.showSourceTriangles
        for k = 1:numel(source.id)
            triangle = [source.P1(k, :); source.P2(k, :); source.P3(k, :); ...
                source.P1(k, :)] .* sourceScale ./ receiverScale;
            plot3(ax, triangle(:, 1), triangle(:, 2), triangle(:, 3), ...
                "k-", "LineWidth", 1.5);
        end
    end

    axis(ax, "equal");
    axis(ax, "tight");
    grid(ax, "on");
    box(ax, "on");
    view(ax, cfg.plot.view);
    xlabel(ax, "East (" + string(cfg.units.receiverLength) + ")");
    ylabel(ax, "North (" + string(cfg.units.receiverLength) + ")");
    zlabel(ax, "Up (" + string(cfg.units.receiverLength) + ")");
    title(ax, titles{panel});
    cb = colorbar(ax);
    cb.Label.String = char("Stress change (" + results.outputStressUnit + ")");
    apply_color_limits(ax, values{panel}, cfg.plot);
end
colormap(fig, char(cfg.plot.colormap));
title(layout, sprintf("Resolved stress, effective friction = %.3g", ...
    results.effectiveFriction));
end

function apply_color_limits(ax, values, plotCfg)
if ~isempty(plotCfg.colorLimits)
    limits = plotCfg.colorLimits;
    if isscalar(limits)
        limits = [-abs(limits), abs(limits)];
    end
    clim(ax, limits);
elseif plotCfg.symmetricColorLimits
    bound = max(abs(values), [], "omitnan");
    if isfinite(bound) && bound > 0
        clim(ax, [-bound, bound]);
    end
end
end
