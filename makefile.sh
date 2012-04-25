#!/bin/sh
# Compiles the jet code.
#
# Be careful with the optimization options you choose, as they may 
# potentially make things worse.
#
# Changelog:
# - Sep. 21 2010: jet_new.f compiles with gfortran and g95, but gives very weird
# results! It works OK only with g77. Since g77 is no longer available, I had
# to compile the code using g77 in windows and use wine to run it. Amazing.

gfortran -O jet_new.f -o jet
#g77 -O jet_new.f -o jet
