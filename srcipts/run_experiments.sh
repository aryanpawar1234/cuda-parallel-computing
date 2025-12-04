#!/bin/bash
# scripts/run_experiments.sh

# Configuration
THREADS=(32 64 128 256)
BLOCKS=(1 2 4 8 16 32 64)
RUNS=5

echo "========================================="
echo "CUDA Parallel Computing Experiments"
echo "========================================="
echo "Configuration:"
echo "  Threads per block: ${THREADS[@]}"
echo "  Number of blocks: ${BLOCKS[@]}"
echo "  Runs per configuration: $RUNS"
echo ""

# Create results directory
mkdir -p results

# ==========================================
# PROBLEM 1: Matrix Squaring
# ==========================================
echo ""
echo "========================================="
echo "PROBLEM 1: Matrix Squaring"
echo "========================================="

cd src/problem1_matrix_square

# Run sequential versions
for SIZE in 2048 4096 8192; do
    echo ""
    echo "Running sequential for size $SIZE..."
    for run in $(seq 1 $RUNS); do
        echo "  Run $run/$RUNS"
        ./sequential $SIZE
    done
done

# Run parallel versions
for SIZE in 2048 4096 8192; do
    echo ""
    echo "Running parallel experiments for size $SIZE..."
    for threads in "${THREADS[@]}"; do
        for blocks in "${BLOCKS[@]}"; do
            echo "  Configuration: Threads=$threads, Blocks=$blocks"
            for run in $(seq 1 $RUNS); do
                echo "    Run $run/$RUNS"
                ./parallel $SIZE $threads $blocks
            done
        done
    done
done

mv *.csv ../../results/
cd ../..

# ==========================================
# PROBLEM 2: Min/Max/Mean
# ==========================================
echo ""
echo "========================================="
echo "PROBLEM 2: Min/Max/Mean"
echo "========================================="

cd src/problem2_min_max_mean

# Run sequential
echo ""
echo "Running sequential..."
for run in $(seq 1 $RUNS); do
    echo "  Run $run/$RUNS"
    ./sequential
done

# Run parallel
echo ""
echo "Running parallel experiments..."
for threads in "${THREADS[@]}"; do
    for blocks in "${BLOCKS[@]}"; do
        echo "  Configuration: Threads=$threads, Blocks=$blocks"
        for run in $(seq 1 $RUNS); do
            echo "    Run $run/$RUNS"
            ./parallel $threads $blocks
        done
    done
done

mv *.csv ../../results/
cd ../..

# ==========================================
# PROBLEM 3: Dot Product
# ==========================================
echo ""
echo "========================================="
echo "PROBLEM 3: Dot Product"
echo "========================================="

cd src/problem3_dot_product

# Run sequential
echo ""
echo "Running sequential..."
for run in $(seq 1 $RUNS); do
    echo "  Run $run/$RUNS"
    ./sequential
done

# Run parallel
echo ""
echo "Running parallel experiments..."
for threads in "${THREADS[@]}"; do
    for blocks in "${BLOCKS[@]}"; do
        echo "  Configuration: Threads=$threads, Blocks=$blocks"
        for run in $(seq 1 $RUNS); do
            echo "    Run $run/$RUNS"
            ./parallel $threads $blocks
        done
    done
done

mv *.csv ../../results/
cd ../..

echo ""
echo "========================================="
echo "All experiments completed!"
echo "Results saved in results/ directory"
echo "========================================="