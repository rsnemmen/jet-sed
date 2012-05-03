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
# - May 2012: g77 is not available either on macports or fink. I found out
# I was able to compile it with the perl script fort77 which uses f2c.

# fort77 jet_new.f -o jet
#gfortran -O jet_new.f -o jet
#g77 -O jet_new.f -o jet
