# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This repository computes spectral energy distributions (SEDs) of stationary, relativistic jets around black holes. The physics follows Spada et al. (2001, MNRAS) for the jet scenario and Piran (1999, Physics Reports) for internal shock equations. Primary use case is fitting observed multi-wavelength radio-to-X-ray spectra of low-luminosity AGN.

## Build

```bash
make   # builds the C++ engine with CMake when available, otherwise via src/Makefile
```

Requirements: C++17 compiler and Python 3.11+. Optional: CMake, NumPy, and Matplotlib.

## Running the model

1. Edit `configs/default.toml` or copy it to a run-specific TOML file.
2. Run `python3 src/run_jet.py configs/default.toml --out-dir runs/default`.

Output: `jet.dat` (SED, two-column ASCII: log10 nu, log10 nuLnu), `jet.toml` (resolved parameter record), and `jet.png` (SED plot, when plotting dependencies are installed).

## Architecture

```
configs/default.toml  ->  src/run_jet.py  ->  jet_cpp  ->  jet.dat / jet.toml  ->  jet.png
```

- **`src/jet_model.cpp`**: C++ numerical model. Integrates emission over jet zones and computes synchrotron emission from thermal and power-law electrons.
- **`src/jet_main.cpp`**: Command-line entry point. Accepts named numeric options, writes the ASCII SED to `jet.dat`, and prints the jet power diagnostic.
- **`src/run_jet.py`**: Python driver. Reads TOML parameters, validates them, builds or locates the C++ engine, writes `jet.dat` and `jet.toml`, and optionally calls `plot_jet.py`.
- **`src/plot_jet.py`**: Python script. Reads `jet.dat` and `jet.toml`, plots the SED with parameters in a legend box, saves `jet.png`.

## Parameters

| Variable | Description | Typical start |
|----------|-------------|---------------|
| `mass_1e6_msun` | BH mass (10^6 solar masses) | empirical estimate |
| `mass_loss_edd` | Jet mass-loss rate (Eddington units) | `1e-6` |
| `p` | Power-law index of electron energy distribution | `2.2` |
| `epsilon_e` | Fraction of shock energy in electrons | `0.1` |
| `epsilon_b` | Fraction of shock energy in magnetic field | `0.01` |
| `half_opening_angle_deg` | Jet half-opening angle (degrees) | `5.73` |
| `lorentz_factor` | Lorentz factor of jet | `10` |
| `xi_e` | Fraction of electrons accelerated by shocks | `0.1` |
| `z0_rs` | Jet-formation region size (Schwarzschild radii) | `10` |
| `viewing_angle_deg` | Viewing angle (degrees) | `30` |
| `ion_temperature_k` | Ion temperature of accretion flow (K) | `6.3e11` |
| `electron_temperature_k` | Electron temperature of accretion flow (K) | `1e9` |
| `beta` | Plasma beta (ratio of gas to total pressure) | `0.9` |

Set these values in `configs/default.toml` or a copied run-specific TOML file. Fix the radio spectrum first by tuning `mass_loss_edd`, `p`, `epsilon_e`, and `epsilon_b` before adjusting other parameters. See Nemmen et al. (2014) section 3.4 for the full fitting procedure.

## Legacy Reference

The original Fortran 77 base code is available on the `legacy` branch for historical reference.

## Physics references

The full physics and application of this code are described in detail in two papers included in `docs/`:

- **`docs/spada2001/paper.tex`** — Spada et al. (2001, MNRAS): the internal shock scenario for relativistic jets, including shell dynamics, shock hydrodynamics, synchrotron/SSC/EC emission, and self-absorption.
- **`docs/nemmen2014/liners.tex`** — Nemmen et al. (2014, MNRAS): application of the jet model to low-luminosity AGN (LINERs), with the fitting procedure (§3.4) and discussion of parameter effects on SEDs (see also the PhD thesis referenced in the README).
