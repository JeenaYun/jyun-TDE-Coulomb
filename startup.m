function rootDir = startup()
%STARTUP Add the TDE-Coulomb source and bundled TDE solver to the path.

rootDir = fileparts(mfilename("fullpath"));
addpath(fullfile(rootDir, "src"));
addpath(fullfile(rootDir, "external", "TDE_Greens"));
end
