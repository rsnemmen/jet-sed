# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This repository computes spectral energy distributions (SEDs) of stationary, relativistic jets around black holes. The physics follows Spada et al. (2001, MNRAS) for the jet scenario and Piran (1999, Physics Reports) for internal shock equations. Primary use case is fitting observed multi-wavelength radio-to-X-ray spectra of low-luminosity AGN.

## Build

```bash
make -C src/   # compiles src/jet.f → src/jet binary using gfortran
```

Requirements: `gfortran`, `perl`. Regression tests also need `pytest`, `numpy`, and `matplotlib`; see `requirements-test.txt`.

## Testing

```bash
python3 -m pytest tests
```

The regression suite builds `src/jet`, runs predefined SED cases in temporary directories, and compares each generated `jet1-2.dat` against golden fixtures in `tests/golden/`.
It prints residual statistics for each case and writes comparison plots plus
residual CSV tables under `build/test-artifacts/sed-regression/`.

When a numerical change is intentional, regenerate the golden fixtures with:

```bash
python3 tests/update_golden.py
```

## Running the model

1. Edit `src/jet.pl`: set model parameters
2. From the output directory, run `./src/jet.pl`

Output: `jet.dat` (SED, two-column ASCII: log10 ν, log10 νLν), `jet.par` (parameter record), and `jet.png` (SED plot)

## Architecture

```
src/jet.pl  →  src/jet.f (via stdin pipe)  →  jet1-2.dat  →  renamed to jet.dat  →  jet.png
```

- **`src/jet.f`**: Fortran 77 code. Reads 13 parameters from stdin, integrates emission over 100 jet zones (logarithmically spaced from `z0` outward), and for each zone computes synchrotron emission from both thermal and power-law electrons over 130 frequency bins. Writes `log10(ν)` vs `log10(νLν)` to `jet1-2.dat`. Internal functions: `mgam1` (gamma function), `mbsl3`/`mbsl4` (modified Bessel functions), `lagr13` (Lagrange interpolation for synchrotron kernel).
- **`src/jet.pl`**: Perl driver. Holds all physical parameters, pipes them to `jet.f` in the required order, renames output, benchmarks runtime, saves a copy of the parameter block to `jet.par`, then calls `plot_jet.py`.
- **`src/plot_jet.py`**: Python script. Reads `jet.dat` and `jet.par`, plots the SED with parameters in a legend box, saves `jet.png`.
- **`spectra/`**: Observed multi-wavelength data for LLAGN (M81, M87, NGC 3379, etc.) used for fitting.
- **`examples/`**: Parameter files (`.par`) and pre-computed `.dat` outputs showing the effect of varying individual parameters (`epsb`, `epse`, `gamma`, `mass`, `mdot`, `p`, `te`, `ti`). IDL scripts (`.pro`) plot these comparisons.

## Parameters (set in `src/jet.pl`)

| Variable | Description | Typical start |
|----------|-------------|---------------|
| `$m` | BH mass (10⁶ M☉) | empirical estimate |
| `$dotmj` | Jet mass-loss rate (Eddington units) | `1e-6` |
| `$p` | Power-law index of electron energy distribution | `2.2` |
| `$epse` | Fraction of shock energy in electrons | `0.1` |
| `$epsb` | Fraction of shock energy in magnetic field | `0.01` |
| `$phi` | Jet half-opening angle (degrees) | `5.73` |
| `$gammaj` | Lorentz factor of jet | `10` |
| `$xie` | Fraction of electrons accelerated by shocks | `0.1` |
| `$z0` | Jet-formation region size (Schwarzschild radii) | `10` |
| `$theta` | Viewing angle (degrees) | `30` |
| `$ti` | Ion temperature of accretion flow (K) | `6.3e11` |
| `$te` | Electron temperature of accretion flow (K) | `1e9` |
| `$beta` | Plasma beta (ratio of gas to total pressure) | `0.9` |

Fortran uses double-precision notation (`1.d0`); the `convDbl` sub in `jet.pl` converts to float notation if needed. Fix the radio spectrum first by tuning `dotmj`, `p`, `epse`, `epsb` before adjusting other parameters. See Nemmen et al. (2014) §3.4 for the full fitting procedure.

## Physics references

The full physics and application of this code are described in detail in two papers included in `docs/`:

- **`docs/spada2001/paper.tex`** — Spada et al. (2001, MNRAS): the internal shock scenario for relativistic jets, including shell dynamics, shock hydrodynamics, synchrotron/SSC/EC emission, and self-absorption. This is the foundational physics paper for `jet.f`.
- **`docs/nemmen2014/liners.tex`** — Nemmen et al. (2014, MNRAS): application of the jet model to low-luminosity AGN (LINERs), with the fitting procedure (§3.4) and discussion of parameter effects on SEDs (see also the PhD thesis referenced in the README).
- **`docs/tese/tese-sed.tex`** — PhD thesis chapter, in Brazilian Portuguese, with additional model and physics context, including the section "Escolha dos parâmetros e efeito destes nos espectros" on parameter choices and their effects on SEDs.
