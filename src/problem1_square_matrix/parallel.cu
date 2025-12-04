// problem1_matrix_square/parallel.cu
#include <iostream>
#include <cstdlib>
#include <ctime>
#include <sys/time.h>
#include <cuda_runtime.h>

using namespace std;

#define TILE_SIZE 32

// Error checking macro
#define CUDA_CHECK(call) \
    do { \
        cudaError_t err = call; \
        if (err != cudaSuccess) { \
            fprintf(stderr, "CUDA error in %s:%d: %s\n", __FILE__, __LINE__, \
                    cudaGetErrorString(err)); \
            exit(EXIT_FAILURE); \
        } \
    } while(0)

// Get time in seconds
double getTime() {
    struct timeval tv;
    gettimeofday(&tv, NULL);
    return tv.tv_sec + tv.tv_usec * 1e-6;
}

// Initialize matrix with random values from {-1, 0, 1}
void initializeMatrix(int* matrix, int N) {
    for (int i = 0; i < N * N; i++) {
        matrix[i] = (rand() % 3) - 1;
    }
}

// CUDA kernel for matrix multiplication using tiled approach
__global__ void matrixMultiplyKernel(int* A, int* B, int* C, int N) {
    __shared__ int tileA[TILE_SIZE][TILE_SIZE];
    __shared__ int tileB[TILE_SIZE][TILE_SIZE];
    
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    
    long long sum = 0;
    
    // Loop over tiles
    for (int t = 0; t < (N + TILE_SIZE - 1) / TILE_SIZE; t++) {
        // Load tile from A
        if (row < N && (t * TILE_SIZE + threadIdx.x) < N)
            tileA[threadIdx.y][threadIdx.x] = A[row * N + t * TILE_SIZE + threadIdx.x];
        else
            tileA[threadIdx.y][threadIdx.x] = 0;
        
        // Load tile from B
        if (col < N && (t * TILE_SIZE + threadIdx.y) < N)
            tileB[threadIdx.y][threadIdx.x] = B[(t * TILE_SIZE + threadIdx.y) * N + col];
        else
            tileB[threadIdx.y][threadIdx.x] = 0;
        
        __syncthreads();
        
        // Compute partial product
        for (int k = 0; k < TILE_SIZE; k++) {
            sum += (long long)tileA[threadIdx.y][k] * tileB[k][threadIdx.x];
        }
        
        __syncthreads();
    }
    
    if (row < N && col < N) {
        C[row * N + col] = sum;
    }
}

// Simple kernel for smaller configurations
__global__ void matrixMultiplySimple(int* A, int* B, int* C, int N) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (row < N && col < N) {
        long long sum = 0;
        for (int k = 0; k < N; k++) {
            sum += (long long)A[row * N + k] * B[k * N + col];
        }
        C[row * N + col] = sum;
    }
}

void saveVerificationData(int* matrix, int N, const char* filename) {
    FILE* fp = fopen(filename, "w");
    if (!fp) return;
    
    long long checksum = 0;
    for (int i = 0; i < N * N; i++) {
        checksum += matrix[i];
    }
    fprintf(fp, "Checksum: %lld\n", checksum);
    fprintf(fp, "Matrix size: %d x %d\n", N, N);
    
    fprintf(fp, "A2[0][0] = %d\n", matrix[0]);
    fprintf(fp, "A2[0][%d] = %d\n", N-1, matrix[N-1]);
    fprintf(fp, "A2[%d][0] = %d\n", N-1, matrix[(N-1)*N]);
    fprintf(fp, "A2[%d][%d] = %d\n", N-1, N-1, matrix[N*N-1]);
    fprintf(fp, "A2[%d][%d] = %d\n", N/2, N/2, matrix[(N/2)*N + N/2]);
    
    fclose(fp);
}

int main(int argc, char** argv) {
    if (argc != 4) {
        cout << "Usage: " << argv[0] << " <matrix_size> <threads_per_block> <num_blocks>" << endl;
        cout << "Example: " << argv[0] << " 2048 32 1" << endl;
        return 1;
    }

    int N = atoi(argv[1]);
    int threadsPerBlock = atoi(argv[2]);
    int numBlocks = atoi(argv[3]);
    
    cout << "=== CUDA Matrix Squaring ===" << endl;
    cout << "Matrix Size: " << N << " x " << N << endl;
    cout << "Threads per block: " << threadsPerBlock << endl;
    cout << "Number of blocks: " << numBlocks << endl;
    
    srand(time(NULL));
    
    // Allocate host memory
    size_t size = N * N * sizeof(int);
    int* h_A = (int*)malloc(size);
    int* h_A2 = (int*)malloc(size);
    
    if (!h_A || !h_A2) {
        cout << "Host memory allocation failed!" << endl;
        return 1;
    }
    
    // Initialize matrix
    initializeMatrix(h_A, N);
    
    // Allocate device memory
    int *d_A, *d_A2;
    CUDA_CHECK(cudaMalloc(&d_A, size));
    CUDA_CHECK(cudaMalloc(&d_A2, size));
    
    // Start timing (including data transfer)
    double start = getTime();
    
    // Copy data to device
    CUDA_CHECK(cudaMemcpy(d_A, h_A, size, cudaMemcpyHostToDevice));
    
    // Configure kernel launch parameters
    dim3 blockDim(threadsPerBlock, threadsPerBlock);
    dim3 gridDim((N + blockDim.x - 1) / blockDim.x, 
                 (N + blockDim.y - 1) / blockDim.y);
    
    // Adjust grid if numBlocks is specified
    if (numBlocks > 1) {
        gridDim.x = min(gridDim.x, numBlocks);
        gridDim.y = min(gridDim.y, numBlocks);
    }
    
    cout << "Grid dimensions: " << gridDim.x << " x " << gridDim.y << endl;
    cout << "Block dimensions: " << blockDim.x << " x " << blockDim.y << endl;
    
    // Launch kernel (use tiled version for better performance)
    if (threadsPerBlock == 32 && N >= 512) {
        matrixMultiplyKernel<<<gridDim, blockDim>>>(d_A, d_A, d_A2, N);
    } else {
        matrixMultiplySimple<<<gridDim, blockDim>>>(d_A, d_A, d_A2, N);
    }
    
    CUDA_CHECK(cudaGetLastError());
    CUDA_CHECK(cudaDeviceSynchronize());
    
    // Copy result back to host
    CUDA_CHECK(cudaMemcpy(h_A2, d_A2, size, cudaMemcpyDeviceToHost));
    
    double end = getTime();
    double elapsed = end - start;
    
    cout << "\nExecution Time: " << elapsed << " seconds" << endl;
    
    // Save verification data
    char filename[100];
    sprintf(filename, "verification_par_%d_%d_%d.txt", N, threadsPerBlock, numBlocks);
    saveVerificationData(h_A2, N, filename);
    cout << "Verification data saved to " << filename << endl;
    
    // Save timing result
    FILE* fp = fopen("parallel_times.csv", "a");
    if (fp) {
        fprintf(fp, "%d,%d,%d,%.6f\n", N, threadsPerBlock, numBlocks, elapsed);
        fclose(fp);
    }
    
    // Cleanup
    CUDA_CHECK(cudaFree(d_A));
    CUDA_CHECK(cudaFree(d_A2));
    free(h_A);
    free(h_A2);
    
    cout << "\n=== Completed ===" << endl;
    return 0;
}