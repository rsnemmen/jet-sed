# Repository Guidelines

## Project Structure & Module Organization

This repository computes spectral energy distributions (SEDs) for relativistic jets.

- `src/jet_model.cpp`: C++ numerical model.
- `src/jet_main.cpp`: Command-line entry point for the C++ engine.
- `src/run_jet.py`: Python driver that reads TOML parameters, runs the engine, and writes outputs.
- `src/plot_jet.py`: Python plotting script for `jet.dat` and `jet.toml`.
- `configs/default.toml`: Default model parameters.
- `src/Makefile`: Builds the native `src/jet_cpp` executable when CMake is unavailable.
- `docs/`: Physics references and paper assets.
- Model outputs include `jet.dat`, `jet.toml`, and `jet.png` in the selected output directory.

## Build, Test, and Development Commands

- `make`: Build the C++ engine with CMake when available, otherwise with `src/Makefile`.
- `make -C src`: Compile `src/jet_main.cpp` and `src/jet_model.cpp` into `src/jet_cpp`.
- `make test`: Build the engine and run the regression tests.
- `python3 src/run_jet.py configs/default.toml --out-dir runs/default`: Run the model from a TOML configuration. Produces `jet.dat`, `jet.toml`, and, if Python dependencies are installed, `jet.png`.
- `python3 src/plot_jet.py --data jet.dat --par jet.toml --out jet.png`: Regenerate the SED plot from existing output files.

Requirements are a C++17 compiler and `python3` 3.11+. Optional dependencies are CMake, `numpy`, and `matplotlib`.

## Coding Style & Naming Conventions

Preserve the existing mixed-language style. For C++, keep the implementation compatible with C++17 and align names with the physics variables exposed through `configs/default.toml` and the command-line flags. For Python, follow PEP 8, use clear function names such as `load_params` and `plot_sed`, and keep plotting behavior non-interactive with the `Agg` backend.

Use ASCII in comments unless a file already uses scientific symbols for labels or plot text.

## Testing Guidelines

For numerical changes, run `make test` and inspect the regression outputs under `build/test-artifacts/sed-regression/` when tests fail. For driver or plotting changes, also run `python3 src/run_jet.py configs/default.toml --out-dir <scratch-dir>` and confirm `jet.dat`, `jet.toml`, and `jet.png` are produced with finite values.

## Commit & Pull Request Guidelines

Git history uses short, imperative summaries, for example `move source files into src/` and `add C++ regression tests`. Keep commit messages concise and behavior-focused.

Pull requests should describe the scientific or workflow impact, list commands run, and mention changed generated outputs. Include before/after plots when model behavior or plotting changes.

## Agent-Specific Instructions

Do not overwrite generated data casually. Keep edits scoped, and document any change that affects numerical output. The original Fortran 77 base code is available on the `legacy` branch for historical reference.
