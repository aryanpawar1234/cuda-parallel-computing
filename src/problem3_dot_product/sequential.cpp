// problem3_dot_product/sequential.cpp
#include <iostream>
#include <cstdlib>
#include <ctime>
#include <sys/time.h>

using namespace std;

#define VECTOR_SIZE 1000000000LL  // 10^9

double getTime() {
    struct timeval tv;
    gettimeofday(&tv, NULL);
    return tv.tv_sec + tv.tv_usec * 1e-6;
}

void initializeVector(int* vec, long long size) {
    cout << "Initializing vector with " << size << " elements..." << endl;
    for (long long i = 0; i < size; i++) {
        vec[i] = (rand() % 3) - 1;  // -1, 0, or 1
        if (i % 100000000 == 0 && i > 0) {
            cout << "  Initialized " << i << " elements..." << endl;
        }
    }
    cout << "Initialization complete!" << endl;
}

long long dotProduct(int* a, int* b, long long size) {
    long long result = 0;
    for (long long i = 0; i < size; i++) {
        result += (long long)a[i] * b[i];
    }
    return result;
}

void saveVerificationData(long long result, const char* filename) {
    FILE* fp = fopen(filename, "w");
    if (!fp) return;
    
    fprintf(fp, "Dot Product: %lld\n", result);
    
    fclose(fp);
}

int main() {
    cout << "=== Sequential Dot Product ===" << endl;
    cout << "Vector Size: 10^9 = " << VECTOR_SIZE << " elements" << endl;
    cout << "Memory required: " << (2 * VECTOR_SIZE * sizeof(int) / (1024.0 * 1024.0 * 1024.0)) << " GB" << endl;
    
    srand(time(NULL));
    
    long long size = VECTOR_SIZE;
    
    // Allocate memory
    int* a = (int*)malloc(size * sizeof(int));
    int* b = (int*)malloc(size * sizeof(int));
    
    if (!a || !b) {
        cout << "Memory allocation failed!" << endl;
        return 1;
    }
    
    // Initialize vectors
    cout << "\nInitializing vector A..." << endl;
    initializeVector(a, size);
    
    cout << "\nInitializing vector B..." << endl;
    initializeVector(b, size);
    
    // Compute dot product
    cout << "\nComputing dot product..." << endl;
    
    double start = getTime();
    long long result = dotProduct(a, b, size);
    double end = getTime();
    
    double elapsed = end - start;
    
    cout << "\nResult:" << endl;
    cout << "  Dot Product: " << result << endl;
    cout << "\nExecution Time: " << elapsed << " seconds" << endl;
    
    // Save verification data
    saveVerificationData(result, "verification_seq_dotproduct.txt");
    cout << "Verification data saved!" << endl;
    
    // Save timing
    FILE* fp = fopen("sequential_times.csv", "a");
    if (fp) {
        fprintf(fp, "dotproduct,%.6f\n", elapsed);
        fclose(fp);
    }
    
    free(a);
    free(b);
    
    cout << "\n=== Completed ===" << endl;
    return 0;
}