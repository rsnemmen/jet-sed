Relativistic jet spectrum
============================

Routines to compute the spectral energy distributions (SEDs) of relativistic jets assuming the internal-shock treatment,  synchrotron self-absorption, and relativistic Doppler boosting.

# Installation

    make

This builds the modern C++ executable. If CMake is available, `make` configures
`build/jet_cpp`; otherwise it falls back to `make -C src` and creates
`src/jet_cpp`.

## Requirements

- C++17 compiler
- Python 3.11+ for TOML support via `tomllib`
- Optional: CMake, NumPy, and Matplotlib

# Quick start

1. Edit `configs/default.toml` or copy it to a new run-specific TOML file.
2. Run the model:

       python3 src/run_jet.py configs/default.toml --out-dir runs/default

3. The output ASCII spectrum is stored in `jet.dat`, the resolved parameters
   are stored in `jet.toml`, and `jet.png` is created when plotting dependencies
   are installed.

# Physics model

The code computes the jet component of a broadband SED model for
low-luminosity active galactic nuclei. In the full model described by
Nemmen et al. (2014), the central engine contains an inner ADAF, an outer
truncated thin disk, and a relativistic jet. This repository implements the
jet SED calculation rather than the full ADAF + thin disk + jet decomposition.

The jet model follows the internal shock picture used by Spada et al. (2001)
and adopted for LLAGN SED fitting by Nemmen et al. (2014). In this scenario,
the central engine ejects plasma with variable velocity. Faster shells catch
slower shells, shocks form, and part of the ordered bulk kinetic energy is
converted into random particle energy and magnetic field energy. The shocked
plasma then radiates, and the observed SED is the sum of emission produced
along the jet.

The implemented calculation assumes a conical, relativistic jet with fixed
half-opening angle, bulk Lorentz factor, and viewing angle. Shocks accelerate
a fraction of the electrons into a nonthermal power-law distribution
$N(\gamma) \propto \gamma^{-p}$. The parameters $\epsilon_e$ and
$\epsilon_b$ set the fractions of post-shock energy stored in accelerated
electrons and magnetic field. The emission is dominated by synchrotron
radiation: the optically thick part mainly shapes the radio spectrum, while
the optically thin part can extend to X-rays in jet-dominated models.

Important simplifying assumptions inherited from the internal-shock treatment
are homogeneous emitting zones, a tangled magnetic field, an average electron
distribution within each zone, synchrotron self-absorption, and relativistic
Doppler boosting. Spada et al. (2001) also discusses inverse Compton emission
and external seed photon fields; this code should be interpreted as the
synchrotron jet component exposed by the current C++ implementation.

## Model parameters you can vary

The parameters are defined in TOML files such as `configs/default.toml`.

| TOML key | Meaning | Default | Typical role |
| --- | --- | ---: | --- |
| `black_hole.mass_1e6_msun` | Black hole mass in units of `10^6 M_sun`. | `3.2e2` | Sets the physical scale through `R_S` and `Mdot_Edd`. Use an empirical mass estimate when available. |
| `accretion.ion_temperature_k` | Ion temperature at the jet base. | `6.3e11` | Usually fixed; the jet spectrum is mainly controlled by nonthermal electrons. |
| `accretion.electron_temperature_k` | Electron temperature at the jet base. | `1e9` | Usually fixed; affects the thermal synchrotron contribution. |
| `accretion.beta` | Ratio of gas pressure to total pressure used for the thermal magnetic field estimate. | `0.9` | Usually fixed unless testing plasma assumptions. |
| `jet.mass_loss_edd` | Jet mass-loss rate in Eddington units, `Mdot_jet / Mdot_Edd`. | `3e-7` | Main luminosity and jet-power normalization. |
| `jet.half_opening_angle_deg` | Jet half-opening angle. | `5.73` | Controls conical expansion, density, optical depth, and emitting area. |
| `jet.viewing_angle_deg` | Angle between the jet axis and the line of sight. | `30` | Controls Doppler boosting. |
| `jet.lorentz_factor` | Bulk Lorentz factor of the jet. | `10` | Controls speed, beaming, shock energetics, and inferred jet power. |
| `jet.z0_rs` | Starting height of the emitting jet in Schwarzschild radii. | `10` | Sets the inner emission scale. |
| `electrons.p` | Power-law index of accelerated electrons. | `2.2` | Controls optically thin spectral slope and X-ray hardness. |
| `electrons.epsilon_e` | Fraction of post-shock energy in accelerated electrons. | `0.1` | Main nonthermal electron energy parameter. |
| `electrons.epsilon_b` | Fraction of post-shock energy in magnetic field. | `0.01` | Main magnetic-field energy parameter. |
| `electrons.xi_e` | Fraction of electrons accelerated into the nonthermal distribution. | `0.1` | Usually fixed; changes the minimum electron Lorentz factor and normalization. |

For SED fitting, start by setting `black_hole.mass_1e6_msun` to the empirical
black hole mass. A common starting point, following the Nemmen et al. fitting
procedure, is `jet.mass_loss_edd ~ 1e-6`, `electrons.p = 2.2`,
`electrons.epsilon_e = 0.1`, and `electrons.epsilon_b = 0.01`. Then vary the
jet parameters until the radio spectrum is reproduced. In many cases the jet
accounts for the radio emission; in some jet-dominated fits it can also
account for much of the broadband SED, including X-rays.

The most important fitting parameters are usually `jet.mass_loss_edd`,
`electrons.p`, `electrons.epsilon_e`, and `electrons.epsilon_b`. The parameter
`electrons.p` is especially diagnostic at high frequencies: for optically thin
jet synchrotron emission, Nemmen et al. use the relation
`Gamma_X = 1 + p/2` for the X-ray photon index. Shock acceleration theory
typically favors `p` in the range `2-3`, so jet-dominated X-rays are naturally
soft (`Gamma_X ~ 2-2.5`). Hard X-ray spectra with `Gamma_X < 2` are therefore
difficult to explain with this jet synchrotron model alone and may require an
ADAF contribution in the broader accretion-jet framework.

For a more complete description of the fit procedure, see section 3.4 in
Nemmen et al. (2014). Section 3.2.3 in Nemmen (PhD thesis) illustrates
the effect of changing the jet parameters in the SEDs.

# Software 

## List of codes and their functions

`jet_model.cpp`
Main C++ implementation for computing SEDs of stationary, relativistic jets.

`jet_main.cpp`
Command-line entry point for the C++ engine.

`run_jet.py`
Python driver that reads TOML parameters, runs the C++ engine, writes resolved
parameters, and optionally plots the SED.

`plot_jet.py`
Python plotting script for `jet.dat` and `jet.toml`.

The original Fortran 77 base code is available on the `legacy` branch for
historical reference.

# References

- **Broad description of models and applications**: [Nemmen et al. (2014)](http://mnras.oxfordjournals.org/content/438/4/2804)
- **Effect of varying parameters**: [Rodrigo Nemmen's PhD thesis](http://hdl.handle.net/10183/16325) (in portuguese). Section 3.2.3 illustrates the effect of changing the jet parameters in the SEDs
- **Detailed physics**: [Spada et al. 2001 MNRAS](https://academic.oup.com/mnras/article/325/4/1559/981796); Piran 1999 for the internal shock equations.

# Citation

If you use this code, please cite: 

- [Nemmen et al. (2014)](http://mnras.oxfordjournals.org/content/438/4/2804): Spectral models for low-luminosity active galactic nuclei in LINERs: the role of advection-dominated accretion and jets
- [Spada et al. (2001)](https://academic.oup.com/mnras/article/325/4/1559/981796): Internal shocks in the jets of radio-loud quasars