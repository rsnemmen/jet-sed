Description of codes and files
=================================

Codes
+++++++

jet1.f
  The original code sent by Feng that computes the jet SED.

jet_new.f
  My modification of Feng's code.

jet.pl
  Perl script that drives jet_new.f.


Datafiles
+++++++++++

./test_pars
  Folder that contains several different models computed with different parameters, to learn about the effect of the parameters on the SED.

Changelog
===========
* May 2nd 2012

jet_new.f compiles without any error message on gfortran. But as soon as you use it to calculate jet models you will realize that the models are completely off. 

I compiled it using the Perl script fort77 on Linux and it worked. Still did not figure out how to compile properly on linux.