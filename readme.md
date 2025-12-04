# CUDA Parallel Computing Project

## Overview
This project implements parallel solutions for three computational problems using CUDA and compares performance against sequential implementations.

## Problems Implemented

1. **Matrix Squaring (A²)**: Computing the square of matrices of sizes 2048×2048, 4096×4096, and 8192×8192
2. **Min, Max, Mean**: Finding minimum, maximum, and mean of an array with 2³⁰ elements
3. **Dot Product**: Computing dot product of two vectors with 10⁹ elements

## Project Structure

```
├── src/                    # Source code for all problems
│   ├── problem1_matrix_square/
│   ├── problem2_min_max_mean/
│   └── problem3_dot_product/
├── results/                # CSV files and Excel workbook
├── plots/                  # Performance graphs
├── report/                 # Detailed report
└── scripts/                # Build and experiment scripts
```

## Requirements

- CUDA Toolkit (11.0 or later)
- GCC/G++ compiler
- GNU Plot (for visualization)
- Python 3.x (for data processing)

## Hardware Used

- **GPU**: NVIDIA P100
- **Platform**: Kaggle GPU environment

## Compilation

### Compile All Problems
```bash
bash scripts/compile_all.sh
```

### Compile Individual Problems
```bash
cd src/problem1_matrix_square
make

cd src/problem2_min_max_mean
make

cd src/problem3_dot_product
make
```

## Running Experiments

### Run All Experiments
```bash
bash scripts/run_experiments.sh
```

### Run Individual Problems

**Problem 1: Matrix Squaring**
```bash
cd src/problem1_matrix_square
./sequential 2048
./parallel 2048 32 1  # threads blocks
```

**Problem 2: Min/Max/Mean**
```bash
cd src/problem2_min_max_mean
./sequential
./parallel 32 1  # threads blocks
```

**Problem 3: Dot Product**
```bash
cd src/problem3_dot_product
./sequential
./parallel 32 1  # threads blocks
```

## Experiment Configuration

- **Thread counts**: 32, 64, 128, 256
- **Block counts**: 1, 2, 4, 8, 16, 32, 64
- **Runs per configuration**: 5 (averaged)

## Results

All results are stored in:
- CSV format: `results/problemX_results.csv`
- Excel format: `results/TEAMNUM_ASSIGN_NUM.xlsx`

## Visualization

Generate plots using:
```bash
cd plots/gnuplot_scripts
gnuplot plot_problem1.gp
gnuplot plot_problem2.gp
gnuplot plot_problem3.gp
```

## Performance Summary

| Problem | Sequential Time | Best Parallel Time | Max Speedup |
|---------|----------------|-------------------|-------------|
| Matrix 8192×8192 | TBD | TBD | TBD |
| Min/Max/Mean | TBD | TBD | TBD |
| Dot Product | TBD | TBD | TBD |

## Author

[Your Name/Team Number]

## License

This project is for educational purposes.