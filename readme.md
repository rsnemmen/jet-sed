Relativistic jet: spectrum
============================

Routines to compute the spectral energy distributions of relativistic jets.

# Installation

    make

Then copy the binary file `jet` to wherever you want.

## Requirements

- Fortran compiler (e.g., gfortran)
- Perl

# Usage

1. edit `jet.pl` and adjust the path to the executables (variable `$jetbinary`)
2. cd to the directory that will contain the SED
3. edit the input file (usually `in.dat`) with the desired model parameters
4. run `jet.pl` to compute the SED 

For visualizing the resulting SEDs, use the code `work/codes/python/model.py`

If you are having trouble finding a global solution, try playing around with `dyntype.pl`. Instead of trying to find automatically the "shooting value" or eigenvalue of the boundary value problem, you input eigenvalues manually and inspect the resulting plots radius vs radial velocity.

## Examples of models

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

More details about models: [Rodrigo Nemmen's PhD thesis](http://hdl.handle.net/10183/16325) (in portuguese), [Yuan et al. (2003)](http://adsabs.harvard.edu/abs/2003ApJ...598..301Y)

Physics: Spada et al. 2001 MNRAS; Piran 1999 for the internal shock equations.

# TODO

- [ ] 

---


&nbsp;

&nbsp;

Copyright (c) 2016, [Rodrigo Nemmen](http://rodrigonemmen.com), [Feng Yuan](http://center.shao.ac.cn/fyuan/yuan.html).
[All rights reserved](http://opensource.org/licenses/BSD-2-Clause).


