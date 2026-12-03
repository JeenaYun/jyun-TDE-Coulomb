clear;
clc;
close all;

run('../startup.m');

%% SIC defaults2.m source parameters

strike = 128;       % degrees clockwise from north
dip    = 70;        % degrees
depth  = 2000;      % upper-edge depth, m
width  = 5000;      % down-dip width, m
length = 5000;      % along-strike length, m

SS = 1;             % positive left-lateral slip, m
DS = 0;             % dip slip, m
TS = 0;             % opening, m

mu = 30e9;          % Pa
nu = 0.25;
lambda = 2*mu*nu/(1 - 2*nu);

%% Construct the SIC rectangular source

phi   = deg2rad(strike);
delta = deg2rad(dip);

% Along-strike and down-dip unit vectors in East-North-Up
strikeVector = [sin(phi), cos(phi), 0];

dipVector = [ ...
    cos(phi)*cos(delta), ...
   -sin(phi)*cos(delta), ...
   -sin(delta)];

% SIC places the midpoint of the upper edge at (0,0)
upperMidpoint = [0, 0, -depth];

upperLeft  = upperMidpoint - 0.5*length*strikeVector;
upperRight = upperMidpoint + 0.5*length*strikeVector;

lowerLeft  = upperLeft  + width*dipVector;
lowerRight = upperRight + width*dipVector;

%% Divide the rectangle into two TDE triangles

% This ordering gives the correct +SS direction for SIC Us = +1 m
source.id = [1; 2];

source.P1 = [
    upperLeft
    upperLeft
];

source.P2 = [
    lowerRight
    lowerLeft
];

source.P3 = [
    upperRight
    lowerRight
];

source.strikeSlip = [SS; SS];
source.dipSlip    = [DS; DS];
source.tensileSlip = [TS; TS];

%% SIC surface observation grid

east  = (-100:1:100)*1000;
north = (-100:1:100)*1000;

[E, N] = meshgrid(east, north);
U = zeros(size(E));

pointsE = E(:);
pointsN = N(:);
pointsU = U(:);

%% Calculate displacement from both triangles

displacementEast  = zeros(numel(pointsE), 1);
displacementNorth = zeros(numel(pointsE), 1);
displacementUp    = zeros(numel(pointsE), 1);

for k = 1:numel(source.id)

    [dE, dN, dU] = TDdispHS( ...
        pointsE, pointsN, pointsU, ...
        source.P1(k,:), ...
        source.P2(k,:), ...
        source.P3(k,:), ...
        source.strikeSlip(k), ...
        source.dipSlip(k), ...
        source.tensileSlip(k), ...
        nu);

    displacementEast  = displacementEast  + dE(:);
    displacementNorth = displacementNorth + dN(:);
    displacementUp    = displacementUp    + dU(:);
end

% Reshape vectors back onto the SIC grid
uEast  = reshape(displacementEast,  size(E));
uNorth = reshape(displacementNorth, size(E));
uUp    = reshape(displacementUp,    size(E));

%% Plot displacement in centimetres

figure('Color', 'w');
tiledlayout(1, 3, 'TileSpacing', 'compact');

nexttile;
imagesc(east/1000, north/1000, 100*uEast);
axis xy equal tight;
xlabel('East (km)');
ylabel('North (km)');
title('East displacement');
colorbar;
% climValue = max(abs(100*uEast), [], 'all');
% if climValue > 0
%     clim([-climValue climValue]);
% end
clim([-6 6]);

nexttile;
imagesc(east/1000, north/1000, 100*uNorth);
axis xy equal tight;
xlabel('East (km)');
ylabel('North (km)');
title('North displacement');
colorbar;
% climValue = max(abs(100*uNorth), [], 'all');
% if climValue > 0
%     clim([-climValue climValue]);
% end
clim([-6 6]);

nexttile;
imagesc(east/1000, north/1000, 100*uUp);
axis xy equal tight;
xlabel('East (km)');
ylabel('North (km)');
title('Up displacement');
colorbar;
% climValue = max(abs(100*uUp), [], 'all');
% if climValue > 0
%     clim([-climValue climValue]);
% end
clim([-6 6]);

colormap(turbo);

sgtitle('SIC default dislocation — displacement (cm)');

%% Save results

save('sic_default_displacement.mat', ...
    'source', 'E', 'N', 'U', ...
    'uEast', 'uNorth', 'uUp', ...
    'strike', 'dip', 'depth', 'width', 'length', ...
    'SS', 'DS', 'TS', 'nu');