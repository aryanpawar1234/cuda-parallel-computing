#!/bin/bash
# scripts/compile_all.sh

echo "========================================="
echo "Compiling all CUDA projects"
echo "========================================="

# Problem 1: Matrix Squaring
echo ""
echo "Compiling Problem 1: Matrix Squaring..."
cd src/problem1_matrix_square
make clean
make
cd ../..

# Problem 2: Min/Max/Mean
echo ""
echo "Compiling Problem 2: Min/Max/Mean..."
cd src/problem2_min_max_mean
make clean
make
cd ../..

# Problem 3: Dot Product
echo ""
echo "Compiling Problem 3: Dot Product..."
cd src/problem3_dot_product
make clean
make
cd ../..

echo ""
echo "========================================="
echo "Compilation completed!"
echo "========================================="