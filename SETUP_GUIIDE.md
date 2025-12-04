# Setup and Execution Guide

## Step 1: Local Development Setup (VS Code)

### 1.1 Initialize Git Repository

```bash
# Create project directory
mkdir cuda-parallel-computing
cd cuda-parallel-computing

# Initialize git
git init

# Create .gitignore
cat > .gitignore << 'EOF'
# Compiled files
*.o
*.obj
*.exe
sequential
parallel

# IDE
.vscode/
.idea/

# OS
.DS_Store

# Temporary
*.tmp
*.csv.bak
~$*.xlsx
EOF
```

### 1.2 Create Project Structure

```bash
# Create directories
mkdir -p src/problem1_matrix_square
mkdir -p src/problem2_min_max_mean
mkdir -p src/problem3_dot_product
mkdir -p results
mkdir -p plots/gnuplot_scripts
mkdir -p report
mkdir -p scripts

# Make scripts executable
chmod +x scripts/*.sh
```

### 1.3 Add Files to Git

```bash
# Add all source files
git add .

# Make initial commit
git commit -m "Initial commit: CUDA parallel computing project structure"
```

### 1.4 Connect to GitHub

```bash
# Create repository on GitHub (via web interface or gh cli)
# Then connect local repo to remote

git remote add origin https://github.com/YOUR_USERNAME/cuda-parallel-computing.git
git branch -M main
git push -u origin main
```

## Step 2: Transfer to Kaggle

### 2.1 Create Kaggle Notebook

1. Go to kaggle.com
2. Create new notebook
3. Enable GPU (P100)
4. Set accelerator to GPU

### 2.2 Clone Repository in Kaggle

```python
# In Kaggle notebook cell
!git clone https://github.com/YOUR_USERNAME/cuda-parallel-computing.git
%cd cuda-parallel-computing
```

### 2.3 Install Dependencies

```python
# Install required packages
!pip install pandas openpyxl numpy matplotlib
```

## Step 3: Compile Code on Kaggle

```python
# Compile all projects
!bash scripts/compile_all.sh
```

### Expected Output:
```
=========================================
Compiling all CUDA projects
=========================================

Compiling Problem 1: Matrix Squaring...
...
Compilation completed!
=========================================
```

## Step 4: Run Experiments

### Option 1: Run All Experiments (Takes ~10-20 hours)

```python
!bash scripts/run_experiments.sh
```

### Option 2: Run Individual Tests (Recommended for testing)

```python
# Test Problem 1
!cd src/problem1_matrix_square && ./sequential 2048
!cd src/problem1_matrix_square && ./parallel 2048 256 64

# Test Problem 2
!cd src/problem2_min_max_mean && ./sequential
!cd src/problem2_min_max_mean && ./parallel 256 64

# Test Problem 3
!cd src/problem3_dot_product && ./sequential
!cd src/problem3_dot_product && ./parallel 256 64
```

### Option 3: Run Subset (Faster, for testing)

```python
# Create test script
test_script = """#!/bin/bash
THREADS=(64 256)
BLOCKS=(16 64)
RUNS=2

cd src/problem1_matrix_square
for SIZE in 2048; do
    echo "Testing matrix size $SIZE"
    ./sequential $SIZE
    for threads in "${THREADS[@]}"; do
        for blocks in "${BLOCKS[@]}"; do
            ./parallel $SIZE $threads $blocks
        done
    done
done
"""

with open('scripts/test_run.sh', 'w') as f:
    f.write(test_script)

!chmod +x scripts/test_run.sh
!bash scripts/test_run.sh
```

## Step 5: Process Results

```python
# Run processing script
!python3 scripts/process_results.py
```

### Expected Output:
```
==================================================
Processing Experiment Results
==================================================
Processing Problem 1: Matrix Squaring...
  Processed 28 configurations
  Best speedup: 45.23x
...
==================================================
```

## Step 6: Generate Plots

```python
# Generate all plots
!cd plots/gnuplot_scripts && gnuplot plot_problem1.gp
!cd plots/gnuplot_scripts && gnuplot plot_problem2.gp
!cd plots/gnuplot_scripts && gnuplot plot_problem3.gp
```

### Alternative: Python Matplotlib (if gnuplot not available)

```python
import pandas as pd
import matplotlib.pyplot as plt

# Read results
df1 = pd.read_csv('results/problem1_results.csv')

# Plot speedup
plt.figure(figsize=(12, 6))
for size in [2048, 4096, 8192]:
    data = df1[df1['size'] == size]
    plt.plot(range(len(data)), data['speedup'], marker='o', label=f'{size}x{size}')

plt.xlabel('Configuration Index')
plt.ylabel('Speedup')
plt.title('Problem 1: Matrix Squaring Speedup')
plt.legend()
plt.grid(True)
plt.savefig('plots/problem1_speedup.png', dpi=300, bbox_inches='tight')
plt.show()
```

## Step 7: Download Results from Kaggle

```python
# Create archive of results
!tar -czf results_archive.tar.gz results/ plots/ report/

# Download using Kaggle's file download
# Or push to GitHub
!git add results/ plots/
!git commit -m "Add experiment results and plots"
!git push origin main
```

## Step 8: Finalize Report

```bash
# Back on local machine
git pull origin main

# Edit report with actual results
code report/REPORT.md

# Commit final version
git add report/
git commit -m "Final report with results and analysis"
git push origin main
```

## Troubleshooting

### CUDA Out of Memory

If you encounter OOM errors:

```python
# Reduce matrix size or array size for testing
# For Problem 1, use smaller matrices first
!cd src/problem1_matrix_square && ./parallel 1024 128 32
```

### Compilation Errors

```python
# Check CUDA version
!nvcc --version

# Check GPU
!nvidia-smi

# Update Makefile arch flag if needed
# Change -arch=sm_60 to your GPU's compute capability
```

### Timing Issues

If experiments take too long:

```python
# Reduce RUNS in run_experiments.sh from 5 to 2
# Reduce configurations to test
# Focus on key configurations: 256 threads, 64 blocks
```

## Verification Checklist

- [ ] All code compiles without errors
- [ ] Sequential versions produce output
- [ ] Parallel versions produce same output as sequential
- [ ] Timing data saved to CSV files
- [ ] Results processed to Excel
- [ ] Plots generated successfully
- [ ] Report completed with actual results
- [ ] Code pushed to GitHub
- [ ] All deliverables ready for submission

## Time Estimates

| Task | Estimated Time |
|------|----------------|
| Setup & Compilation | 30 minutes |
| Problem 1 (all configs) | 6-8 hours |
| Problem 2 (all configs) | 4-6 hours |
| Problem 3 (all configs) | 4-6 hours |
| Processing & Plotting | 30 minutes |
| Report Writing | 2-3 hours |
| **Total** | **~20 hours** |

## Tips for Efficient Execution

1. **Run overnight**: Start experiments before sleeping
2. **Use tmux/screen**: Keep session alive if disconnected
3. **Monitor GPU**: Use `nvidia-smi -l 1` to watch GPU usage
4. **Save checkpoints**: Commit results periodically
5. **Test first**: Run small configs before full experiment