Relativistic jet: spectrum
============================

Routines to compute the spectral energy distributions of relativistic jets.

# Installation

    make

Then copy the binary file `jet` to wherever you want.

## Requirements

- Fortran compiler (e.g., gfortran)
- Perl
- Python 3, for regression tests and optional plotting
- `pytest`, `numpy`, and `matplotlib` for regression tests; see `requirements-test.txt`

# Quick start

1. Build the Fortran executable:

       make

2. Edit `src/jet.pl` to set the model parameters.
3. `cd` to the directory that will contain the SED output files.
4. Run the driver script:

       /path/to/repo/src/jet.pl

   This writes the spectrum to `jet.dat`, stores the model parameters in `jet.par`, and, if Python plotting dependencies are installed, creates `jet.png`.

# Testing

Run the SED regression suite with:

    python3 -m pytest tests

The tests build the Fortran executable, run predefined SED cases in temporary directories, and compare the outputs against golden fixtures in `tests/golden/`. They also print residual statistics and write comparison plots plus residual CSV tables under `build/test-artifacts/sed-regression/`.

When a numerical change is intentional, regenerate the golden fixtures with:

    python3 tests/update_golden.py

## Parameters

I usually set the black hole mass to the empirical estimate and begin with the initial values `dotmj=1E-6`,`p=2.2`, `epse=0.1` and `epsb = 0.01`. Then I vary the values until I get the radio spectra well. Sometimes the jet model accounts for the whole SED, even X-rays. 

For a more complete description of the fit procedure, see section 3.4 in Nemmen et al. 2014. Section 3.2.3 in Nemmen (2009, PhD thesis) illustrates the effect of changing the jet parameters in the SEDs.

Several examples of input parameter files are included in the `examples` folder, along with `IDL` scripts (ugh).



# Software 

## List of codes and their functions

`jet.f`
Main code for computing SED of a stationary, relativistic jet.

`jet.old.f`
Original code.

```
jet.pl    
│
└───jet.f
```

`jet.pl`
Perl script that drives `jet.f`.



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
