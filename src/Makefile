CXX = c++
CXXFLAGS = -O2 -std=c++17 -Wall -Wextra -pedantic

all: jet_cpp

jet_cpp: jet_main.cpp jet_model.cpp jet_model.hpp
	$(CXX) $(CXXFLAGS) jet_main.cpp jet_model.cpp -o jet_cpp

clean:
	rm -f jet_cpp *.o *.mod *_new *_alone
