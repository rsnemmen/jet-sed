FC = gfortran
FFLAGS = -O -ffixed-line-length-none
CXX = c++
CXXFLAGS = -O2 -std=c++17 -Wall -Wextra -pedantic
#OBJS = pram.o main.o bnd.o calcha.o calflx.o calsf.o caluu.o cdtcfl.o correction.o coord.o ct.o func.o grid.o hll.o mdgrmhd.o mpisub.o physfunc.o rec.o recov.o restar.o rkt.o

all: jet_cpp

jet_cpp: jet_main.cpp jet_model.cpp jet_model.hpp
	$(CXX) $(CXXFLAGS) jet_main.cpp jet_model.cpp -o jet_cpp

legacy: jet

jet: jet.f
	$(FC) $(FFLAGS) jet.f -o jet

clean:
	rm -f jet jet_cpp *.o *.mod *_new *_alone
