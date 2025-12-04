# problem1_matrix_square/Makefile

NVCC = nvcc
CXX = g++
CXXFLAGS = -O3 -Wall
NVCCFLAGS = -O3 -arch=sm_60

all: sequential parallel

sequential: sequential.cpp
	$(CXX) $(CXXFLAGS) sequential.cpp -o sequential

parallel: parallel.cu
	$(NVCC) $(NVCCFLAGS) parallel.cu -o parallel

clean:
	rm -f sequential parallel *.txt *.csv

.PHONY: all clean