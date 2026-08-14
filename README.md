# TDE-Coulomb

**Coulomb, shear, and normal stress changes on 3-D rectangular receiver faults from triangular slip models.**

![MATLAB](https://img.shields.io/badge/MATLAB-R2025b-E16737.svg)
![License](https://img.shields.io/badge/license-MIT-blue.svg)

TDE-Coulomb is a MATLAB workflow that calculates the elastic stress tensor
produced by one or more triangular dislocation patches, resolves the combined
tensor on any number of rectangular receiver patches, and creates publication-
ready 3-D plots.

The stress calculation uses the analytical elastic half-space solution of
[Nikkhoo and Walter (2015)](https://doi.org/10.1093/gji/ggv035). Each source
triangle can have its own strike-slip, dip-slip, and tensile-slip components.
Stress from all source triangles is summed by linear superposition before it
is resolved on the receiver faults.

![Synthetic normal, shear, and Coulomb stress changes](results/synthetic/synthetic_coulomb.png)

## Features

- Multiple triangular source patches with spatially variable slip
- Multiple 3-D rectangular receiver patches or fault segments
- Normal, rake-parallel shear, and Coulomb stress changes
- Configurable elasticity, friction, Skempton coefficient, units, and rake
- Optional midpoint quadrature over each receiver patch
- Configurable normal polarity, plotting, color limits, and output location
- MAT, CSV, PNG, and MATLAB FIG output
- Synthetic example and automated analytical/numerical validation
- Bundled triangular-dislocation stress kernel; no external toolbox is needed
  for the example

## Requirements

- MATLAB R2025b is tested
- No MATLAB add-on toolbox is required for the bundled example

The code may work with other recent MATLAB releases, but they have not been
validated.

## Quick start

Clone or download the repository, open MATLAB in its root folder, and run:

```matlab
run_example
```

The example reads one triangular source model and a 12-patch rectangular
receiver model. It writes the following products to `results/synthetic`:

- `synthetic_coulomb.mat` — complete results, geometry, input, and configuration
- `synthetic_coulomb.csv` — patch-level tensor and resolved stresses
- `synthetic_coulomb.png` — three-panel 3-D stress plot
- `synthetic_coulomb.fig` — editable MATLAB figure

Run the validation suite with:

```matlab
addpath("tests")
run_tests
```

## Calculation

For each receiver sample point, the total ENU stress tensor is the sum of the
contributions from all `N` triangular source patches:

```math
\Delta\boldsymbol{\sigma}_{\mathrm{total}}
= \sum_{k=1}^{N}\Delta\boldsymbol{\sigma}_k.
```

The traction on a receiver plane with unit normal `n` is

```math
\mathbf{t}=\Delta\boldsymbol{\sigma}_{\mathrm{total}}\mathbf{n}.
```

Normal stress, shear stress in the receiver rake direction `r`, and Coulomb
stress are

```math
\Delta\sigma_n=\mathbf{n}\cdot\mathbf{t}, \qquad
\Delta\tau=\mathbf{r}\cdot\mathbf{t}, \qquad
\Delta\mathrm{CFS}=\Delta\tau+\mu'\Delta\sigma_n,
```

where the effective friction coefficient is, by default,

```math
\mu'=\mu(1-B),
```

and `B` is the configured Skempton coefficient. A direct effective-friction
override is also available.

## Use your own model

Copy `config/example_config.m`, rename it for your project, and edit the input,
unit, physical, receiver, plotting, and output settings:

```matlab
rootDir = pwd;
run(fullfile(rootDir, "startup.m"));
addpath(fullfile(rootDir, "config"));

cfg = example_config();
cfg.input.sourceFile = "/path/to/triangular_source.txt";
cfg.input.receiverFile = "/path/to/rectangular_receivers.txt";
cfg.output.directory = fullfile(rootDir, "results", "my_model");

results = tdecoulomb.run(cfg);
```

### Important configuration fields

| Control | Meaning |
|---|---|
| `units.sourceLength` | source coordinate unit: `m`, `km`, `cm`, or `mm` |
| `units.receiverLength` | receiver coordinate unit |
| `units.sourceSlip` | source slip unit |
| `units.outputStress` | `Pa`, `kPa`, `MPa`, or `bar` |
| `physics.shearModulusPa` | shear modulus in Pa |
| `physics.poissonRatio` | Poisson ratio, greater than -1 and less than 0.5 |
| `physics.friction` | static friction coefficient |
| `physics.skempton` | coefficient used in `mu' = mu(1-B)` |
| `physics.effectiveFriction` | optional direct override of `mu'` |
| `receiver.rakeDegrees` | empty to infer rake, scalar for all patches, or one value per patch |
| `receiver.fallbackRakeDegrees` | rake when receiver SS and DS are both zero |
| `receiver.normalSign` | `-1` for the default upward normal; `+1` reverses polarity |
| `receiver.samplesAlongStrike` | midpoint samples along receiver length |
| `receiver.samplesDownDip` | midpoint samples along receiver width |
| `receiver.observationOffset` | optional normal offset in receiver coordinate units |
| `plot.colorLimits` | empty for automatic, a scalar symmetric bound, or `[min max]` |

All available controls and defaults are documented in
[`config/example_config.m`](config/example_config.m).

## Triangular source format

The triangular model is a whitespace- or comma-delimited numeric file with one
row per source patch and 13 columns:

```text
id  P1_E P1_N P1_U  P2_E P2_N P2_U  P3_E P3_N P3_U  SS DS TS
```

For example, a model containing two triangular slip patches is written as:

```text
# id  P1_E P1_N P1_U  P2_E P2_N P2_U  P3_E P3_N P3_U  SS  DS  TS
1     0   -6   -1      0    0   -1      0   -3   -9      1.0 0.0 0.0
2     0    0   -1      0    6   -1      0    3   -9      0.8 0.2 0.0
```

- Coordinates are East, North, Up.
- Half-space elevations must be at or below zero.
- Geometry uses `cfg.units.sourceLength`.
- SS, DS, and TS use `cfg.units.sourceSlip`.
- Blank lines and lines beginning with `#` or `%` are ignored.
- There is no fixed limit on the number of source rows.

Vertex order is important. `TDstressHS` derives its strike, dip, and normal
basis from P1, P2, and P3. Preserve the vertex ordering used by the slip
inversion that generated the model.

### Source mesh already in MATLAB

If the triangular model is stored as a vertex array and connectivity matrix,
it can be passed directly without writing a text file:

```matlab
% nodes:     nNode-by-3 [East North Up]
% triangles: nTriangle-by-3 node indices
% ss, ds, ts: one value per triangle

source.id = (1:size(triangles, 1))';
source.P1 = nodes(triangles(:, 1), :);
source.P2 = nodes(triangles(:, 2), :);
source.P3 = nodes(triangles(:, 3), :);
source.strikeSlip = ss(:);
source.dipSlip = ds(:);
source.tensileSlip = ts(:);

receiver = tdecoulomb.read_receiver_model(cfg.input.receiverFile);
cfg = tdecoulomb.validate_config(cfg);
results = tdecoulomb.compute(source, receiver, cfg);
```

## Rectangular receiver format

The receiver model follows the 13-column format described in
[`docs/receiver_format.txt`](docs/receiver_format.txt):

| Column | Field |
|---:|---|
| 1 | fault segment index |
| 2 | fault patch index |
| 3 | number of patches in this layer |
| 4–6 | reference-corner East, North, Up |
| 7 | along-strike patch length |
| 8 | down-dip patch width |
| 9 | strike in degrees clockwise from North |
| 10 | dip in degrees down to the right of strike |
| 11 | topography at the patch top |
| 12–13 | receiver strike-slip and dip-slip components |

The reference point is the upper-left patch corner. The rectangle extends from
that point along strike and then down dip. East, North, and Up are positive.

Column 11 is retained as metadata and is not added to the Up coordinate in
column 6. Columns 12–13 define the expected receiver slip direction:

```math
\mathrm{rake}=\operatorname{atan2}(DS,SS).
```

Their magnitude does not affect the calculated stress. When both values are
zero, `receiver.fallbackRakeDegrees` is used. A configured
`receiver.rakeDegrees` overrides the file values.

## Receiver sampling

With the default 1-by-1 sampling, stress is evaluated at the center of each
receiver patch. Increasing `samplesAlongStrike` and `samplesDownDip` evaluates
the full tensor at a midpoint grid and averages its six components over the
patch before resolving the stresses.

This is useful where stress varies substantially across a large receiver
patch. It is numerical midpoint quadrature, not an analytical surface
integral. Avoid evaluating directly on a source edge or dislocation surface.

## Sign conventions

The TDE kernel returns the symmetric ENU tensor in this order:

```text
[Sxx Syy Szz Sxy Sxz Syz]
```

This repository defines:

- positive normal stress as tension/unclamping;
- positive shear stress in the prescribed receiver rake direction; and
- positive Coulomb stress as promoting failure under the stated convention.

The default `receiver.normalSign = -1` produces the upward-pointing normal for
a conventional right-hand-dipping receiver. Reversing the normal changes the
reported shear polarity but not the normal stress. Always confirm the source
vertex order, receiver normal, and rake conventions against the conventions of
the original slip inversion.

## Output table

The CSV contains one row per rectangular receiver patch:

- segment and patch identifiers;
- receiver-center East, North, and Up coordinates;
- strike, dip, and rake;
- all six ENU tensor components;
- normal, shear, and Coulomb stress changes.

CSV stresses use `cfg.units.outputStress`. The MAT output additionally stores
SI-valued stresses, source and receiver structures, constructed geometry, and
the complete configuration.

## Validation

`tests/run_tests.m` checks:

- rectangular corner, center, normal, and rake geometry;
- tensor resolution against a known analytical result;
- zero stress for zero source slip;
- linear scaling of stress with source slip;
- finite end-to-end synthetic results;
- CSV, MAT, PNG, and FIG generation.

Run all checks before using a modified version of the code in research:

```matlab
addpath("tests")
run_tests
```

## Repository layout

```text
TDE-Coulomb/
├── config/                 User-editable configuration
├── docs/                   Input-format documentation
├── examples/               Synthetic source and receiver models
├── external/TDE_Greens/    Nikkhoo-Walter stress kernels
├── results/                Bundled synthetic validation output
├── src/+tdecoulomb/        MATLAB package implementation
├── tests/                  Validation suite
├── run_example.m           Quick-start entry point
└── startup.m               MATLAB path setup
```

## Performance

Runtime scales approximately with

```text
number of source triangles × number of receiver sample points.
```

Large models are supported, but models with many thousands of source patches
and dense receiver quadrature may benefit from source batching or parallel
execution in a future extension.

## Limitations

- Homogeneous, isotropic elastic half-space
- Static stress changes only
- No viscoelasticity or dynamic stress calculation
- No pore-pressure diffusion model; Skempton modifies effective friction only
- Numerical receiver-patch averaging rather than analytical surface integration
- Source and receiver coordinates must share a consistent origin and ENU frame
- Observation points must not lie on source singularities

## Citation

If this repository contributes to a publication, cite the triangular
dislocation solution used by the stress kernel:

> Nikkhoo, M., & Walter, T. R. (2015). Triangular dislocation: an analytical,
> artefact-free solution. *Geophysical Journal International, 201*, 1117–1139.
> https://doi.org/10.1093/gji/ggv035

BibTeX:

```bibtex
@article{NikkhooWalter2015,
  author  = {Nikkhoo, Mehdi and Walter, Thomas R.},
  title   = {Triangular dislocation: an analytical, artefact-free solution},
  journal = {Geophysical Journal International},
  volume  = {201},
  pages   = {1117--1139},
  year    = {2015},
  doi     = {10.1093/gji/ggv035}
}
```

## License

The new TDE-Coulomb workflow is released under the [MIT License](LICENSE).
The bundled `TDstressHS.m` and `TDstressFS.m` retain their original authorship,
copyright, license, citation, and warranty notices.
