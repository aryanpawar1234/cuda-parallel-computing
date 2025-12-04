// problem2_min_max_mean/parallel.cu
#include <iostream>
#include <cstdlib>
#include <ctime>
#include <sys/time.h>
#include <climits>
#include <cuda_runtime.h>

using namespace std;

#define ARRAY_SIZE (1 << 30)  // 2^30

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

void initializeArray(int* arr, long long size) {
    for (long long i = 0; i < size; i++) {
        arr[i] = rand() % 1000000000;
    }
}

// Kernel to compute partial min, max, and sum
__global__ void minMaxSumKernel(int* data, int* min_out, int* max_out, long long* sum_out, long long n) {
    extern __shared__ int sdata[];
    int* s_min = sdata;
    int* s_max = sdata + blockDim.x;
    long long* s_sum = (long long*)(sdata + 2 * blockDim.x);
    
    int tid = threadIdx.x;
    long long idx = blockIdx.x * blockDim.x + threadIdx.x;
    long long gridSize = blockDim.x * gridDim.x;
    
    // Initialize shared memory
    int local_min = INT_MAX;
    int local_max = INT_MIN;
    long long local_sum = 0;
    
    // Grid-stride loop
    for (long long i = idx; i < n; i += gridSize) {
        int val = data[i];
        if (val < local_min) local_min = val;
        if (val > local_max) local_max = val;
        local_sum += val;
    }
    
    s_min[tid] = local_min;
    s_max[tid] = local_max;
    s_sum[tid] = local_sum;
    __syncthreads();
    
    // Reduction within block
    for (int s = blockDim.x / 2; s > 0; s >>= 1) {
        if (tid < s) {
            if (s_min[tid + s] < s_min[tid]) s_min[tid] = s_min[tid + s];
            if (s_max[tid + s] > s_max[tid]) s_max[tid] = s_max[tid + s];
            s_sum[tid] += s_sum[tid + s];
        }
        __syncthreads();
    }
    
    // Write block result
    if (tid == 0) {
        min_out[blockIdx.x] = s_min[0];
        max_out[blockIdx.x] = s_max[0];
        sum_out[blockIdx.x] = s_sum[0];
    }
}

void saveVerificationData(int min_val, int max_val, double mean_val, int threads, int blocks, const char* filename) {
    FILE* fp = fopen(filename, "w");
    if (!fp) return;
    
    fprintf(fp, "Threads: %d, Blocks: %d\n", threads, blocks);
    fprintf(fp, "Min: %d\n", min_val);
    fprintf(fp, "Max: %d\n", max_val);
    fprintf(fp, "Mean: %.6f\n", mean_val);
    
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
    
    cout << "=== CUDA Min/Max/Mean ===" << endl;
    cout << "Array Size: 2^30 = " << ARRAY_SIZE << " elements" << endl;
    cout << "Threads per block: " << threadsPerBlock << endl;
    cout << "Number of blocks: " << numBlocks << endl;
    
    srand(time(NULL));
    
    long long size = ARRAY_SIZE;
    
    // Allocate host memory
    int* h_data = (int*)malloc(size * sizeof(int));
    if (!h_data) {
        cout << "Host memory allocation failed!" << endl;
        return 1;
    }
    
    // Initialize array
    cout << "Initializing array..." << endl;
    initializeArray(h_data, size);
    
    // Allocate device memory
    int *d_data;
    int *d_min, *d_max;
    long long *d_sum;
    
    CUDA_CHECK(cudaMalloc(&d_data, size * sizeof(int)));
    CUDA_CHECK(cudaMalloc(&d_min, numBlocks * sizeof(int)));
    CUDA_CHECK(cudaMalloc(&d_max, numBlocks * sizeof(int)));
    CUDA_CHECK(cudaMalloc(&d_sum, numBlocks * sizeof(long long)));
    
    // Start timing
    double start = getTime();
    
    // Copy data to device
    CUDA_CHECK(cudaMemcpy(d_data, h_data, size * sizeof(int), cudaMemcpyHostToDevice));
    
    // Launch kernel
    int sharedMemSize = 2 * threadsPerBlock * sizeof(int) + threadsPerBlock * sizeof(long long);
    minMaxSumKernel<<<numBlocks, threadsPerBlock, sharedMemSize>>>(d_data, d_min, d_max, d_sum, size);
    
    CUDA_CHECK(cudaGetLastError());
    CUDA_CHECK(cudaDeviceSynchronize());
    
    // Copy results back
    int* h_min = (int*)malloc(numBlocks * sizeof(int));
    int* h_max = (int*)malloc(numBlocks * sizeof(int));
    long long* h_sum = (long long*)malloc(numBlocks * sizeof(long long));
    
    CUDA_CHECK(cudaMemcpy(h_min, d_min, numBlocks * sizeof(int), cudaMemcpyDeviceToHost));
    CUDA_CHECK(cudaMemcpy(h_max, d_max, numBlocks * sizeof(int), cudaMemcpyDeviceToHost));
    CUDA_CHECK(cudaMemcpy(h_sum, d_sum, numBlocks * sizeof(long long), cudaMemcpyDeviceToHost));
    
    // Final reduction on CPU
    int final_min = INT_MAX;
    int final_max = INT_MIN;
    long long final_sum = 0;
    
    for (int i = 0; i < numBlocks; i++) {
        if (h_min[i] < final_min) final_min = h_min[i];
        if (h_max[i] > final_max) final_max = h_max[i];
        final_sum += h_sum[i];
    }
    
    double final_mean = (double)final_sum / size;
    
    double end = getTime();
    double elapsed = end - start;
    
    cout << "\nResults:" << endl;
    cout << "  Minimum: " << final_min << endl;
    cout << "  Maximum: " << final_max << endl;
    cout << "  Mean: " << final_mean << endl;
    cout << "\nExecution Time: " << elapsed << " seconds" << endl;
    
    // Save verification data
    char filename[100];
    sprintf(filename, "verification_par_minmaxmean_%d_%d.txt", threadsPerBlock, numBlocks);
    saveVerificationData(final_min, final_max, final_mean, threadsPerBlock, numBlocks, filename);
    
    // Save timing
    FILE* fp = fopen("parallel_times.csv", "a");
    if (fp) {
        fprintf(fp, "minmaxmean,%d,%d,%.6f\n", threadsPerBlock, numBlocks, elapsed);
        fclose(fp);
    }
    
    // Cleanup
    CUDA_CHECK(cudaFree(d_data));
    CUDA_CHECK(cudaFree(d_min));
    CUDA_CHECK(cudaFree(d_max));
    CUDA_CHECK(cudaFree(d_sum));
    free(h_data);
    free(h_min);
    free(h_max);
    free(h_sum);
    
    cout << "\n=== Completed ===" << endl;
    return 0;
}