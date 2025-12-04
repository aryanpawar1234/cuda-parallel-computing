// problem1_matrix_square/sequential.cpp
#include <iostream>
#include <cstdlib>
#include <ctime>
#include <sys/time.h>

using namespace std;

// Function to get time in seconds
double getTime() {
    struct timeval tv;
    gettimeofday(&tv, NULL);
    return tv.tv_sec + tv.tv_usec * 1e-6;
}

// Initialize matrix with random values from {-1, 0, 1}
void initializeMatrix(int* matrix, int N) {
    for (int i = 0; i < N * N; i++) {
        matrix[i] = (rand() % 3) - 1;  // Generates -1, 0, or 1
    }
}

// Matrix multiplication: C = A * B (row-major order)
void matrixMultiply(int* A, int* B, int* C, int N) {
    for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++) {
            long long sum = 0;
            for (int k = 0; k < N; k++) {
                sum += (long long)A[i * N + k] * B[k * N + j];
            }
            C[i * N + j] = sum;
        }
    }
}

// Print a small portion of matrix for verification
void printMatrixSample(int* matrix, int N, int sample_size = 5) {
    cout << "Sample " << sample_size << "x" << sample_size << " from top-left:" << endl;
    for (int i = 0; i < min(sample_size, N); i++) {
        for (int j = 0; j < min(sample_size, N); j++) {
            cout << matrix[i * N + j] << " ";
        }
        cout << endl;
    }
}

// Save verification data to file
void saveVerificationData(int* matrix, int N, const char* filename) {
    FILE* fp = fopen(filename, "w");
    if (!fp) return;
    
    // Save checksum and some sample values for verification
    long long checksum = 0;
    for (int i = 0; i < N * N; i++) {
        checksum += matrix[i];
    }
    fprintf(fp, "Checksum: %lld\n", checksum);
    fprintf(fp, "Matrix size: %d x %d\n", N, N);
    
    // Save corners and center
    fprintf(fp, "A2[0][0] = %d\n", matrix[0]);
    fprintf(fp, "A2[0][%d] = %d\n", N-1, matrix[N-1]);
    fprintf(fp, "A2[%d][0] = %d\n", N-1, matrix[(N-1)*N]);
    fprintf(fp, "A2[%d][%d] = %d\n", N-1, N-1, matrix[N*N-1]);
    fprintf(fp, "A2[%d][%d] = %d\n", N/2, N/2, matrix[(N/2)*N + N/2]);
    
    fclose(fp);
}

int main(int argc, char** argv) {
    if (argc != 2) {
        cout << "Usage: " << argv[0] << " <matrix_size>" << endl;
        cout << "Example: " << argv[0] << " 2048" << endl;
        return 1;
    }

    int N = atoi(argv[1]);
    cout << "=== Sequential Matrix Squaring ===" << endl;
    cout << "Matrix Size: " << N << " x " << N << endl;
    
    // Seed random number generator
    srand(time(NULL));
    
    // Allocate memory
    size_t size = N * N * sizeof(int);
    int* A = (int*)malloc(size);
    int* A2 = (int*)malloc(size);
    
    if (!A || !A2) {
        cout << "Memory allocation failed!" << endl;
        return 1;
    }
    
    // Initialize matrix A
    cout << "Initializing matrix A..." << endl;
    initializeMatrix(A, N);
    
    cout << "Matrix A sample:" << endl;
    printMatrixSample(A, N);
    
    // Compute A^2 = A * A
    cout << "\nComputing A^2..." << endl;
    double start = getTime();
    matrixMultiply(A, A, A2, N);
    double end = getTime();
    
    double elapsed = end - start;
    cout << "\nExecution Time: " << elapsed << " seconds" << endl;
    
    // Print result sample
    cout << "\nMatrix A^2 sample:" << endl;
    printMatrixSample(A2, N);
    
    // Save verification data
    char filename[100];
    sprintf(filename, "verification_seq_%d.txt", N);
    saveVerificationData(A2, N, filename);
    cout << "\nVerification data saved to " << filename << endl;
    
    // Save timing result
    FILE* fp = fopen("sequential_times.csv", "a");
    if (fp) {
        fprintf(fp, "%d,%.6f\n", N, elapsed);
        fclose(fp);
    }
    
    // Cleanup
    free(A);
    free(A2);
    
    cout << "\n=== Completed ===" << endl;
    return 0;
}