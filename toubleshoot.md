# Troubleshooting Guide

## Common Issues and Solutions

### 1. Compilation Errors

#### Issue: "nvcc: command not found"
**Solution:**
```bash
# Check CUDA installation
which nvcc
echo $PATH

# Add CUDA to PATH if needed
export PATH=/usr/local/cuda/bin:$PATH
```

#### Issue: "undefined reference to `cudaMalloc`"
**Solution:**
```makefile
# Make sure Makefile uses nvcc, not g++
NVCC = nvcc
parallel: parallel.cu
    $(NVCC) $(NVCCFLAGS) parallel.cu -o parallel
```

#### Issue: "error: identifier "__shared__" is undefined"
**Solution:**
```bash
# Ensure file extension is .cu not .cpp
mv parallel.cpp parallel.cu
```

#### Issue: "architecture mismatch" or "sm_XX not supported"
**Solution:**
```makefile
# Update Makefile architecture flag
# For P100: use sm_60
# For T4: use sm_75
NVCCFLAGS = -O3 -arch=sm_60
```

---

### 2. Runtime Errors

#### Issue: "CUDA error: out of memory"
**Problem 1 Solution:**
```cpp
// Reduce matrix size for testing
./sequential 1024  // Instead of 2048
./parallel 1024 128 16
```

**Problem 2/3 Solution:**
```cpp
// Use smaller array for testing
#define ARRAY_SIZE (1 << 28)  // Instead of (1 << 30)
#define VECTOR_SIZE 100000000LL  // Instead of 1000000000LL
```

#### Issue: "illegal memory access"
**Solution:**
```cuda
// Add bounds checking in kernel
if (row < N && col < N) {
    // ... compute
}

// Check grid/block dimensions
printf("Grid: %d x %d, Block: %d x %d\n", 
       gridDim.x, gridDim.y, blockDim.x, blockDim.y);
```

#### Issue: Results don't match between sequential and parallel
**Solution:**
```cpp
// Check for overflow
// Use long long for large sums
long long sum = 0;  // Not int

// Check random seed
srand(42);  // Use fixed seed for consistency

// Print intermediate values
printf("Checksum: %lld\n", checksum);
```

---

### 3. Performance Issues

#### Issue: Parallel version slower than sequential
**Possible Causes:**
1. **Too few threads**: Try 256 threads per block
2. **Memory transfer overhead**: Check if including cudaMemcpy in timing
3. **Wrong kernel**: Ensure using optimized version

**Solution:**
```cuda
// Check kernel launch config
dim3 blockDim(256, 1);  // More threads
dim3 gridDim(64, 1);     // More blocks

// Use shared memory for reduction
extern __shared__ int sdata[];

// Ensure coalesced memory access
int tid = blockIdx.x * blockDim.x + threadIdx.x;
```

#### Issue: GPU utilization low
**Check with:**
```bash
# Monitor GPU usage
nvidia-smi -l 1

# Look for:
# - GPU Utilization should be > 80%
# - Memory usage should be high
# - No throttling
```

**Solution:**
```cuda
// Increase work per thread
for (int i = idx; i < n; i += gridSize) {
    // Process multiple elements
}

// Increase grid size
int numBlocks = min((n + threadsPerBlock - 1) / threadsPerBlock, 2048);
```

---

### 4. Data Verification Issues

#### Issue: "Checksum mismatch"
**Debug Steps:**
```bash
# Print checksums
cat verification_seq_*.txt
cat verification_par_*.txt

# Compare specific values
diff -y verification_seq_2048.txt verification_par_2048_256_64.txt
```

**Solution:**
```cpp
// Use consistent data initialization
srand(12345);  // Fixed seed

// Save more verification points
fprintf(fp, "Corner values:\n");
fprintf(fp, "Top-left: %d\n", matrix[0]);
fprintf(fp, "Top-right: %d\n", matrix[N-1]);
fprintf(fp, "Bottom-left: %d\n", matrix[(N-1)*N]);
fprintf(fp, "Bottom-right: %d\n", matrix[N*N-1]);
```

#### Issue: "Mean values slightly different"
**Explanation**: Floating-point precision
```cpp
// Expected: Small differences due to rounding
// Sequential: 499.123456
// Parallel:   499.123458
// This is ACCEPTABLE if difference < 0.01%

// Check:
double diff = fabs(seq_mean - par_mean);
double percent = (diff / seq_mean) * 100;
printf("Difference: %.6f (%.4f%%)\n", diff, percent);

// Accept if < 0.01%
if (percent < 0.01) {
    printf("✓ Results match within tolerance\n");
}
```

---

### 5. Kaggle-Specific Issues

#### Issue: "Session expired / GPU disconnected"
**Solution:**
```python
# Save progress frequently
!git add results/*.csv
!git commit -m "Checkpoint: Problem 1 complete"
!git push origin main

# Resume from checkpoint
!git pull origin main
# Continue with next problem
```

#### Issue: "Out of GPU quota"
**Solution:**
```python
# Check remaining time
# Settings → Accelerator → GPU quota

# If low on time:
# 1. Reduce configurations
THREADS=(128 256)
BLOCKS=(32 64)

# 2. Reduce runs
RUNS=3  # Instead of 5

# 3. Test smallest sizes first
# Problem 1: Start with 2048 only
```

#### Issue: "Kernel keeps restarting"
**Solution:**
```python
# Check memory usage
!free -h

# If low memory:
# Close other notebooks
# Restart kernel: Runtime → Restart Runtime
# Clear output: Edit → Clear All Outputs
```

---

### 6. Data Processing Issues

#### Issue: "process_results.py fails"
**Debug:**
```python
import pandas as pd

# Check CSV file exists and readable
!ls -lh results/*.csv
!head -10 results/parallel_times.csv

# Check format
df = pd.read_csv('results/parallel_times.csv', names=['size', 'threads', 'blocks', 'time'])
print(df.head())
print(df.dtypes)
```

**Common Problems:**
```python
# Empty file
if df.empty:
    print("ERROR: No data in CSV")
    
# Wrong number of columns
print(f"Columns: {len(df.columns)}")  # Should be 4

# NaN values
print(df.isnull().sum())
```

#### Issue: "Excel file won't open"
**Solution:**
```bash
# Check file size
ls -lh results/*.xlsx

# Recreate if corrupt
rm results/TEAM01_ASSIGN01.xlsx
python3 scripts/process_results.py
```

---

### 7. Plotting Issues

#### Issue: "gnuplot: command not found"
**Solution:**
```bash
# Install gnuplot
sudo apt-get update
sudo apt-get install gnuplot

# Or use Python alternative
python3 scripts/generate_plots.py
```

#### Issue: "Plots look wrong"
**Debug:**
```python
import pandas as pd

# Check data range
df = pd.read_csv('results/problem1_results.csv')
print(df['speedup'].describe())

# Look for:
# - Negative speedups (BUG)
# - Extremely high speedups (> 1000x, probably BUG)
# - All zeros (NO DATA)
```

#### Issue: "Cannot display plots in notebook"
**Solution:**
```python
from IPython.display import Image, display

# Display each plot
for i in [1, 2, 3]:
    print(f"\nProblem {i} Speedup:")
    display(Image(f'plots/problem{i}_speedup.png'))
```

---

### 8. Git Issues

#### Issue: "Large files / push rejected"
**Solution:**
```bash
# Check file sizes
du -sh results/* plots/*

# If Excel file too large:
git rm --cached results/TEAM01_ASSIGN01.xlsx
# Upload manually to submission system

# Add to .gitignore
echo "*.xlsx" >> .gitignore
```

#### Issue: "Merge conflict"
**Solution:**
```bash
# If working from multiple places
git fetch origin
git reset --hard origin/main

# Or merge
git pull origin main
# Resolve conflicts manually
git add .
git commit -m "Resolve merge conflict"
```

---

### 9. Performance Debugging

#### Check Expected Performance:

**Problem 1 (8192×8192):**
- Sequential: ~3000-5000 seconds
- Parallel: ~50-150 seconds
- Expected speedup: 30-100×

**Problem 2 (2³⁰ elements):**
- Sequential: ~5-10 seconds
- Parallel: ~0.5-2 seconds
- Expected speedup: 5-20×

**Problem 3 (10⁹ elements):**
- Sequential: ~3-8 seconds
- Parallel: ~0.3-1 seconds
- Expected speedup: 5-20×

**If speedups much lower:**
```bash
# Profile the code
nvprof ./parallel 2048 256 64

# Check:
# - Kernel execution time vs memcpy time
# - Grid/block configuration
# - Memory bandwidth utilization
```

---

### 10. Emergency Recovery

#### Lost all results?
```python
# If you have git commits
!git log --oneline
!git checkout <commit-hash> results/

# If you have Kaggle output saved
# Download from output tab of old session
```

#### Corrupted experiment?
```python
# Identify bad runs
df = pd.read_csv('results/parallel_times.csv')
df = df[df['time'] > 0]  # Remove zeros
df = df[df['time'] < 10000]  # Remove outliers

# Re-run specific configuration
!cd src/problem1_matrix_square && \
  for i in {1..5}; do ./parallel 2048 256 64; done
```

#### Need to restart everything?
```bash
# Clean slate
rm -rf results/*.csv plots/*.png
make clean -C src/problem1_matrix_square
make clean -C src/problem2_min_max_mean
make clean -C src/problem3_dot_product

# Recompile
bash scripts/compile_all.sh

# Run minimal test
bash scripts/test_run.sh
```

---

## Getting Help

### Before Asking:
1. ✅ Check this troubleshooting guide
2. ✅ Read error message carefully
3. ✅ Try suggested solutions
4. ✅ Check CUDA documentation

### When Asking:
Include:
- Exact error message
- Command that caused error
- GPU model
- CUDA version (`nvcc --version`)
- Relevant code snippet

### Resources:
- CUDA Documentation: https://docs.nvidia.com/cuda/
- NVIDIA Forums: https://forums.developer.nvidia.com/
- Stack Overflow: [cuda] tag
- Course TA / Professor office hours

---

## Validation Commands

Run these to validate your setup:

```bash
# 1. Check all files present
ls -R src/ | grep -E "\.(cpp|cu|Makefile)$"

# 2. Verify compilation
bash scripts/compile_all.sh && echo "✓ Compilation OK"

# 3. Quick test all problems
(cd src/problem1_matrix_square && ./sequential 512 && ./parallel 512 64 8) && \
(cd src/problem2_min_max_mean && ./sequential && ./parallel 64 8) && \
(cd src/problem3_dot_product && ./sequential && ./parallel 64 8) && \
echo "✓ All programs working"

# 4. Check results format
head -3 results/parallel_times.csv && echo "✓ Results format OK"

# 5. Verify plots
ls plots/*.png | wc -l  # Should be 8+
```

---

## Prevention Tips

1. **Commit frequently**: After each major step
2. **Test first**: Use small sizes before full run
3. **Monitor GPU**: Keep nvidia-smi running
4. **Save checkpoints**: Don't lose hours of computation
5. **Verify early**: Check results match after each problem
6. **Document issues**: Note any problems and solutions

---

**Remember**: Most issues have simple solutions. Take a deep breath, read error messages carefully, and work through them systematically!