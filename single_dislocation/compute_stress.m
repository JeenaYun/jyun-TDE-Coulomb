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

%% Calculate stress from both triangles

stressPa = zeros(numel(pointsE), 6);

for k = 1:numel(source.id)
    stressPa = stressPa + TDstressHS( ...
        pointsE, pointsN, pointsU, ...
        source.P1(k,:), source.P2(k,:), source.P3(k,:), ...
        source.strikeSlip(k), ...
        source.dipSlip(k), ...
        source.tensileSlip(k), ...
        mu, lambda);
end

stressMPa = stressPa/1e6;

Sxx = reshape(stressMPa(:,1), size(E));
Syy = reshape(stressMPa(:,2), size(E));
Sxy = reshape(stressMPa(:,4), size(E));

%% Plot surface horizontal stress components

figure('Color', 'w');
tiledlayout(1,3, 'TileSpacing', 'compact');

nexttile;
imagesc(east/1000, north/1000, Sxx);
axis xy equal tight;
xlabel('East (km)');
ylabel('North (km)');
title('\Delta\sigma_{EE}');
colorbar;

nexttile;
imagesc(east/1000, north/1000, Syy);
axis xy equal tight;
xlabel('East (km)');
ylabel('North (km)');
title('\Delta\sigma_{NN}');
colorbar;

nexttile;
imagesc(east/1000, north/1000, Sxy);
axis xy equal tight;
xlabel('East (km)');
ylabel('North (km)');
title('\Delta\sigma_{EN}');
colorbar;

colormap(turbo);

%% Save the test

save('sic_default_tde.mat', ...
    'source', 'E', 'N', 'U', 'stressPa', 'stressMPa', ...
    'strike', 'dip', 'depth', 'width', 'length', ...
    'SS', 'DS', 'TS', 'mu', 'nu');