// problem2_min_max_mean/sequential.cpp
#include <iostream>
#include <cstdlib>
#include <ctime>
#include <sys/time.h>
#include <climits>

using namespace std;

#define ARRAY_SIZE (1 << 30)  // 2^30 = 1,073,741,824

double getTime() {
    struct timeval tv;
    gettimeofday(&tv, NULL);
    return tv.tv_sec + tv.tv_usec * 1e-6;
}

void initializeArray(int* arr, long long size) {
    cout << "Initializing array with " << size << " elements..." << endl;
    for (long long i = 0; i < size; i++) {
        arr[i] = rand() % 1000000000;  // 0 to 10^9 - 1
        if (i % 100000000 == 0 && i > 0) {
            cout << "  Initialized " << i << " elements..." << endl;
        }
    }
    cout << "Initialization complete!" << endl;
}

void findMinMaxMean(int* arr, long long size, int& min_val, int& max_val, double& mean_val) {
    min_val = INT_MAX;
    max_val = INT_MIN;
    long long sum = 0;
    
    for (long long i = 0; i < size; i++) {
        if (arr[i] < min_val) min_val = arr[i];
        if (arr[i] > max_val) max_val = arr[i];
        sum += arr[i];
    }
    
    mean_val = (double)sum / size;
}

void saveVerificationData(int min_val, int max_val, double mean_val, const char* filename) {
    FILE* fp = fopen(filename, "w");
    if (!fp) return;
    
    fprintf(fp, "Min: %d\n", min_val);
    fprintf(fp, "Max: %d\n", max_val);
    fprintf(fp, "Mean: %.6f\n", mean_val);
    
    fclose(fp);
}

int main() {
    cout << "=== Sequential Min/Max/Mean ===" << endl;
    cout << "Array Size: 2^30 = " << ARRAY_SIZE << " elements" << endl;
    cout << "Memory required: " << (ARRAY_SIZE * sizeof(int) / (1024.0 * 1024.0 * 1024.0)) << " GB" << endl;
    
    srand(time(NULL));
    
    // Allocate memory
    long long size = ARRAY_SIZE;
    int* arr = (int*)malloc(size * sizeof(int));
    
    if (!arr) {
        cout << "Memory allocation failed!" << endl;
        return 1;
    }
    
    // Initialize array
    initializeArray(arr, size);
    
    // Compute min, max, mean
    cout << "\nComputing Min, Max, and Mean..." << endl;
    int min_val, max_val;
    double mean_val;
    
    double start = getTime();
    findMinMaxMean(arr, size, min_val, max_val, mean_val);
    double end = getTime();
    
    double elapsed = end - start;
    
    cout << "\nResults:" << endl;
    cout << "  Minimum: " << min_val << endl;
    cout << "  Maximum: " << max_val << endl;
    cout << "  Mean: " << mean_val << endl;
    cout << "\nExecution Time: " << elapsed << " seconds" << endl;
    
    // Save verification data
    saveVerificationData(min_val, max_val, mean_val, "verification_seq_minmaxmean.txt");
    cout << "Verification data saved!" << endl;
    
    // Save timing
    FILE* fp = fopen("sequential_times.csv", "a");
    if (fp) {
        fprintf(fp, "minmaxmean,%.6f\n", elapsed);
        fclose(fp);
    }
    
    free(arr);
    
    cout << "\n=== Completed ===" << endl;
    return 0;
}