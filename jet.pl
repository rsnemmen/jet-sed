#!/usr/bin/perl -w
#
# Passes many arguments to the fortran code sent by Feng Yuan that
# calculates the spectrum of the jet. You need first to 
# compile this code (of course).
#
# Requires the code jet_new.f, my modification of Feng's code.

# Needed so that I can plot with Gnuplot
use FileHandle; # see http://perl.plover.com/FAQs/Buffering.html

# Module needed to benchmark the execution time of the code
use Benchmark; # see http://perldoc.perl.org/Benchmark.html
$bench0 = new Benchmark;

# Module needed for copying files without using an external program
use File::Copy;

# Input parameters
# ==================
# Black hole mass (in 10^6 Solar masses)
$m="1.6d2";
# Mdot_jet (mass-loss rate in the jet in Eddington units)
$dotmj="1.8d-6";
# p (power-law index of energy distribution of accelerated electrons)
$p="2.1d0";
# epsilon_e (fraction of energy in accelerated electrons)
$epse="0.01d0";
# epsilon_B (fraction of energy in magnetic field)
$epsb="0.01d0";
# phi (half-opening angle of jet)
$phi="5.73d0";
# Gamma_j (Lorentz factor of electrons in jet)
$gammaj="2.3d0"; 
# xi_e (fraction of electrons that are accelerated by the shock)
$xie="0.1d0";
# z0 (size of the jet-formation region)
$z0="10d0";
# inclination angle of jet
$theta="30d0";

# Ti (ion temperature in the accretion flow)
$ti="6.3d11";
# Te (electron temperature in the accretion flow)
$te="1d9";
# beta
$beta="0.9";

# Spectrum filename
$outfile="jet.dat";
# Name of parameter file (output)
$parfile="jet.par";
# ============================================



# Opens pipe to ADAF dynamics code
#open(JET,"|~/Documents/work/projects/liners/jetcode/jet");
open(JET,"|wine ~/Wine\\ Files/drive_c/jet.exe")  or 
    die "Cannot open jet code! \n";  # stupid workaround in order to be able to run Feng's code, compiled with g77 in windows

print JET "$m \n";
print JET "$ti \n";
print JET "$te \n";
print JET "$beta \n";
print JET "$dotmj \n";
print JET "$phi \n";
print JET "$theta \n";
print JET "$gammaj \n";
print JET "$z0 \n";
print JET "$p \n";
print JET "$epse \n";
print JET "$epsb \n";
print JET "$xie \n";

close(JET);

# Renames the output of the fortran code to the assigned filename
move("jet1-2.dat",$outfile)  or 
    die "Cannot rename spectrum file. \n";
print "\nCreated spectrum file: $outfile \n";

# For benchmarking the execution time
$bench1 = new Benchmark;
$dbench = timediff($bench1, $bench0);
print "\nThe code took: ", timestr($dbench),"\n";

# Creates text file with parameters used
system("awk 'NR>18 && NR<53' jet.pl > $parfile") == 0 or 
    die "Cannot create parameter file. \n";
print "\nCreated parameter file: $parfile \n";







# Function that converts from the double numeric format (1.d0) to real (1.e0)
sub convDbl {
   $temp=$_[0];
   $temp =~ s/d/e/;
   return $temp;
}









