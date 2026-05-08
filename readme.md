Relativistic jet: spectrum
============================

Routines to compute the spectral energy distributions of relativistic jets.

# Installation

    make

This builds the modern C++ executable. If CMake is available, `make` configures
`build/jet_cpp`; otherwise it falls back to `make -C src` and creates
`src/jet_cpp`.

## Requirements

- C++17 compiler
- Python 3.11+ for TOML support via `tomllib`
- Optional: CMake, NumPy, and Matplotlib
- Legacy only: Fortran compiler (e.g., gfortran) and Perl

# Quick start

1. Edit `configs/default.toml` or copy it to a new run-specific TOML file.
2. Run the model:

       python3 src/run_jet.py configs/default.toml --out-dir runs/default

3. The output ASCII spectrum is stored in `jet.dat`, the resolved parameters
   are stored in `jet.toml`, and `jet.png` is created when plotting dependencies
   are installed.

To run the legacy Fortran/Perl workflow, build it with `make legacy` and then run
`src/jet.pl` from the directory that should receive the output files.

## Parameters

I usually set the black hole mass to the empirical estimate and begin with the initial values `dotmj=1E-6`,`p=2.2`, `epse=0.1` and `epsb = 0.01`. Then I vary the values until I get the radio spectra well. Sometimes the jet model accounts for the whole SED, even X-rays. 

For a more complete description of the fit procedure, see section 3.4 in Nemmen et al. 2014. Section 3.2.3 in Nemmen (2009, PhD thesis) illustrates the effect of changing the jet parameters in the SEDs.

Several examples of input parameter files are included in the `examples` folder, along with `IDL` scripts (ugh).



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
Python plotting script for `jet.dat` and either legacy `jet.par` or modern
`jet.toml`.

`jet.f`
Legacy Fortran implementation retained as a reference for regression testing.

`jet.old.f`
Original code.

`jet.pl`
Legacy Perl script that drives `jet.f`.



## Description of folders

`./examples`
  Folder that contains several different models computed with different parameters, to learn about the effect of the parameters on the SED.


# References

General, succint description of SED models: [Nemmen et al. (2014)](http://mnras.oxfordjournals.org/content/438/4/2804)

More details about models: [Rodrigo Nemmen's PhD thesis](http://hdl.handle.net/10183/16325) (in portuguese). Section 3.2.3 illustrates the effect of changing the jet parameters in the SEDs

Physics: Spada et al. 2001 MNRAS; Piran 1999 for the internal shock equations.

# TODO

- [ ] fix weird error: compiled jet code gives nonsensical SEDs 
- [ ] convert IDL scripts to python

---


&nbsp;

&nbsp;

Copyright (c) 2016, [Rodrigo Nemmen](http://rodrigonemmen.com), [Feng Yuan](http://center.shao.ac.cn/fyuan/yuan.html).
[All rights reserved](http://opensource.org/licenses/BSD-2-Clause).

