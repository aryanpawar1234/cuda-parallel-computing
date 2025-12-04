// problem3_dot_product/parallel.cu
#include <iostream>
#include <cstdlib>
#include <ctime>
#include <sys/time.h>
#include <cuda_runtime.h>

using namespace std;

#define VECTOR_SIZE 1000000000LL  // 10^9

#define CUDA_CHECK(call) \
    do { \
        cudaError_t err = call; \
        if (err != cudaSuccess) { \
            fprintf(stderr, "CUDA error in %s:%d: %s\n", __FILE__, __LINE__, \
                    cudaGetErrorString(err)); \
            exit(EXIT_FAILURE); \
        } \
    } while(0)

double getTime() {
    struct timeval tv;
    gettimeofday(&tv, NULL);
    return tv.tv_sec + tv.tv_usec * 1e-6;
}

void initializeVector(int* vec, long long size) {
    for (long long i = 0; i < size; i++) {
        vec[i] = (rand() % 3) - 1;  // -1, 0, or 1
    }
}

// CUDA kernel for dot product
__global__ void dotProductKernel(int* a, int* b, long long* partial_sums, long long n) {
    extern __shared__ long long sdata[];
    
    int tid = threadIdx.x;
    long long idx = blockIdx.x * blockDim.x + threadIdx.x;
    long long gridSize = blockDim.x * gridDim.x;
    
    // Initialize shared memory
    long long sum = 0;
    
    // Grid-stride loop to handle large arrays
    for (long long i = idx; i < n; i += gridSize) {
        sum += (long long)a[i] * b[i];
    }
    
    sdata[tid] = sum;
    __syncthreads();
    
    // Reduction within block
    for (int s = blockDim.x / 2; s > 0; s >>= 1) {
        if (tid < s) {
            sdata[tid] += sdata[tid + s];
        }
        __syncthreads();
    }
    
    // Write block result
    if (tid == 0) {
        partial_sums[blockIdx.x] = sdata[0];
    }
}

void saveVerificationData(long long result, int threads, int blocks, const char* filename) {
    FILE* fp = fopen(filename, "w");
    if (!fp) return;
    
    fprintf(fp, "Threads: %d, Blocks: %d\n", threads, blocks);
    fprintf(fp, "Dot Product: %lld\n", result);
    
    fclose(fp);
}

int main(int argc, char** argv) {
    if (argc != 3) {
        cout << "Usage: " << argv[0] << " <threads_per_block> <num_blocks>" << endl;
        cout << "Example: " << argv[0] << " 256 64" << endl;
        return 1;
    }

    int threadsPerBlock = atoi(argv[1]);
    int numBlocks = atoi(argv[2]);
    
    cout << "=== CUDA Dot Product ===" << endl;
    cout << "Vector Size: 10^9 = " << VECTOR_SIZE << " elements" << endl;
    cout << "Threads per block: " << threadsPerBlock << endl;
    cout << "Number of blocks: " << numBlocks << endl;
    
    srand(time(NULL));
    
    long long size = VECTOR_SIZE;
    
    // Allocate host memory
    int* h_a = (int*)malloc(size * sizeof(int));
    int* h_b = (int*)malloc(size * sizeof(int));
    
    if (!h_a || !h_b) {
        cout << "Host memory allocation failed!" << endl;
        return 1;
    }
    
    // Initialize vectors
    cout << "Initializing vectors..." << endl;
    initializeVector(h_a, size);
    initializeVector(h_b, size);
    
    // Allocate device memory
    int *d_a, *d_b;
    long long *d_partial_sums;
    
    CUDA_CHECK(cudaMalloc(&d_a, size * sizeof(int)));
    CUDA_CHECK(cudaMalloc(&d_b, size * sizeof(int)));
    CUDA_CHECK(cudaMalloc(&d_partial_sums, numBlocks * sizeof(long long)));
    
    // Start timing
    double start = getTime();
    
    // Copy data to device
    CUDA_CHECK(cudaMemcpy(d_a, h_a, size * sizeof(int), cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(d_b, h_b, size * sizeof(int), cudaMemcpyHostToDevice));
    
    // Launch kernel
    int sharedMemSize = threadsPerBlock * sizeof(long long);
    dotProductKernel<<<numBlocks, threadsPerBlock, sharedMemSize>>>(d_a, d_b, d_partial_sums, size);
    
    CUDA_CHECK(cudaGetLastError());
    CUDA_CHECK(cudaDeviceSynchronize());
    
    // Copy partial sums back
    long long* h_partial_sums = (long long*)malloc(numBlocks * sizeof(long long));
    CUDA_CHECK(cudaMemcpy(h_partial_sums, d_partial_sums, numBlocks * sizeof(long long), cudaMemcpyDeviceToHost));
    
    // Final reduction on CPU
    long long result = 0;
    for (int i = 0; i < numBlocks; i++) {
        result += h_partial_sums[i];
    }
    
    double end = getTime();
    double elapsed = end - start;
    
    cout << "\nResult:" << endl;
    cout << "  Dot Product: " << result << endl;
    cout << "\nExecution Time: " << elapsed << " seconds" << endl;
    
    // Save verification data
    char filename[100];
    sprintf(filename, "verification_par_dotproduct_%d_%d.txt", threadsPerBlock, numBlocks);
    saveVerificationData(result, threadsPerBlock, numBlocks, filename);
    
    // Save timing
    FILE* fp = fopen("parallel_times.csv", "a");
    if (fp) {
        fprintf(fp, "dotproduct,%d,%d,%.6f\n", threadsPerBlock, numBlocks, elapsed);
        fclose(fp);
    }
    
    // Cleanup
    CUDA_CHECK(cudaFree(d_a));
    CUDA_CHECK(cudaFree(d_b));
    CUDA_CHECK(cudaFree(d_partial_sums));
    free(h_a);
    free(h_b);
    free(h_partial_sums);
    
    cout << "\n=== Completed ===" << endl;
    return 0;
}