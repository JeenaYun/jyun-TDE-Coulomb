clear;
D = load('sic_default_displacement.mat');

%% Plot displacement in centimetres

figure('Color', 'w');
tiledlayout(1,3, 'TileSpacing', 'compact');

nexttile;
imagesc(D.E(1,:)/1000, D.N(:,1)/1000, 100*D.uEast);
axis xy equal tight;
xlabel('East (km)');
ylabel('North (km)');
title('East displacement');
colorbar;
clim([-6 6]);

nexttile;
imagesc(D.E(1,:)/1000, D.N(:,1)/1000, 100*D.uNorth);
axis xy equal tight;
xlabel('East (km)');
ylabel('North (km)');
title('North displacement');
colorbar;
clim([-6 6]);

nexttile;
imagesc(D.E(1,:)/1000, D.N(:,1)/1000, 100*D.uUp);
axis xy equal tight;
xlabel('East (km)');
ylabel('North (km)');
title('Vertical displacement');
colorbar;
clim([-6 6]);

colormap(turbo);
sgtitle('Displacement (cm)');

%% Extract vertical-displacement profile nearest to y = 0

[~, yIndex] = min(abs(D.N(:,1)));

selectedY = D.N(yIndex,1);

fprintf('Extracting profile at y = %.6f km\n', selectedY/1000);

% Match the SIC text-file units:
% column 1: East coordinate in km
% column 2: vertical displacement in cm
xProfileKm   = D.E(yIndex,:).' / 1000;
uUpProfileCm = 100 * D.uUp(yIndex,:).';

profileData = [xProfileKm, uUpProfileCm];

%% Plot the profile

figure('Color', 'w');

plot(xProfileKm, uUpProfileCm, '-k', 'LineWidth', 1.5);

xlabel('East distance (km)');
ylabel('Vertical displacement (cm)');
title(sprintf( ...
    'Vertical displacement at y = %.3f km', ...
    selectedY/1000));

xlim([-100 100]);
grid on;
box on;

%% Save the two-column text file

outputFile = 'surface_uz_profile_tde.txt';

writematrix(profileData, outputFile, 'Delimiter', 'tab');

fprintf('Saved profile to %s\n', outputFile);