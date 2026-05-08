# Repository Guidelines

## Project Structure & Module Organization

This repository computes spectral energy distributions (SEDs) for relativistic jets.

- `src/jet.f`: Fortran 77 numerical model.
- `src/jet.pl`: Perl driver that supplies model parameters, runs the binary, and writes outputs.
- `src/plot_jet.py`: Python plotting script for `jet.dat` and `jet.par`.
- `src/Makefile`: Builds the native `src/jet` executable.
- `tests/`: `pytest` SED regression suite and golden-output fixtures.
- `build/test-artifacts/sed-regression/`: Generated regression plots and residual tables.
- `examples/`: Reference parameter files, precomputed spectra, IDL plotting scripts, and generated plots.
- `spectra/`: Observed multi-wavelength spectra used for fitting.
- `docs/`: Physics references and paper assets.
- `docs/tese/tese-sed.tex`: PhD thesis chapter, in Brazilian Portuguese, with more model and physics context, including parameter choices and their effects on spectra.
- Root-level `jet.dat`, `jet.par`, and `jet.png`: generated outputs from recent runs.

## Build, Test, and Development Commands

- `make -C src`: Compile `src/jet.f` into `src/jet` using `gfortran`.
- `make -C src clean`: Remove Fortran build artifacts.
- `python3 -m pytest tests`: Run the SED regression suite.
- `./src/jet.pl`: Run the model from the current output directory. Produces `jet.dat`, `jet.par`, and, if Python dependencies are installed, `jet.png`.
- `python3 src/plot_jet.py --data jet.dat --par jet.par --out jet.png`: Regenerate the SED plot from existing output files.

Requirements are `gfortran`, `perl`, `python3`, `numpy`, and `matplotlib`. Test dependencies are listed in `requirements-test.txt`.

## Coding Style & Naming Conventions

Preserve the existing mixed-language style. For Fortran, keep fixed-format Fortran 77 conventions unless deliberately modernizing a contained routine. For Perl, keep parameter names aligned with the physics variables in `src/jet.pl` (`$dotmj`, `$gammaj`, `$epsb`). For Python, follow PEP 8, use clear function names such as `parse_par` and `plot_sed`, and keep plotting behavior non-interactive with the `Agg` backend.

Use ASCII in comments unless a file already uses scientific symbols for labels or plot text.

## Testing Guidelines

The automated regression suite is in `tests/`. Run `python3 -m pytest tests` to build `src/jet`, execute predefined SED cases in temporary directories, and compare each generated `jet1-2.dat` against golden fixtures under `tests/golden/`. The tests check row counts, two-column shape, increasing frequency grids, finite values, and numerical agreement within tolerance. They also print residual statistics and write per-case comparison plots plus residual CSV tables under `build/test-artifacts/sed-regression/`.

When a numerical change is intentional, regenerate the golden fixtures with `python3 tests/update_golden.py` and review the resulting `tests/golden/*/jet.dat` and `params.json` changes. For Python-only plotting changes, run `python3 src/plot_jet.py --data jet.dat --par jet.par --out jet.png`.

## Commit & Pull Request Guidelines

Git history uses short, imperative summaries, for example `move source files into src/` and `add Python SED plotter that auto-runs after jet.pl`. Keep commit messages concise and behavior-focused.

Pull requests should describe the scientific or workflow impact, list commands run, and mention changed generated outputs. Include before/after plots when model behavior or plotting changes.

## Agent-Specific Instructions

Do not overwrite generated data or example spectra casually. Treat `examples/` and `spectra/` as reference material unless the task explicitly updates them. Keep edits scoped, and document any change that affects numerical output.
