FC = gfortran
FFLAGS = -O -ffixed-line-length-none
#OBJS = pram.o main.o bnd.o calcha.o calflx.o calsf.o caluu.o cdtcfl.o correction.o coord.o ct.o func.o grid.o hll.o mdgrmhd.o mpisub.o physfunc.o rec.o recov.o restar.o rkt.o

all: jet 

jet: jet.f
	$(FC) $(FFLAGS) jet.f -o jet

clean:
	rm -f jet *.o *.mod *_new *_alone
