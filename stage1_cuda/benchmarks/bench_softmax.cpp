#include "../softmax/softmax.h"
#include "../utils/timer.h"
#include "../utils/check.cuh"
#include <algorithm>
#include <vector>
#include <cmath>
#include <iostream>

int main() {
    int N = 1024;

    std::vector<float> h_input(N, 1.0f);
    std::vector<float> h_output_naive(N);
    std::vector<float> h_output_optimized(N);
    std::vector<float> h_output_cpu(N);

    float *d_input, *d_output;

    CUDA_CHECK(cudaMalloc(&d_input, N * sizeof(float)));
    CUDA_CHECK(cudaMalloc(&d_output, N * sizeof(float)));

    CUDA_CHECK(cudaMemcpy(d_input, h_input.data(), N * sizeof(float), cudaMemcpyHostToDevice));

    softmax_cpu(h_input.data(), h_output_cpu.data(), N);

    Timer t;
    t.start();
    softmax_gpu_naive(d_input, d_output, N);
    CUDA_CHECK(cudaDeviceSynchronize());
    double naive_time = t.stop();

    t.start();
    softmax_gpu(d_input, d_output, N);
    CUDA_CHECK(cudaDeviceSynchronize());
    double optimized_time = t.stop();

    CUDA_CHECK(cudaMemcpy(h_output_optimized.data(), d_output, N * sizeof(float), cudaMemcpyDeviceToHost));

    softmax_gpu_naive(d_input, d_output, N);
    CUDA_CHECK(cudaDeviceSynchronize());
    CUDA_CHECK(cudaMemcpy(h_output_naive.data(), d_output, N * sizeof(float), cudaMemcpyDeviceToHost));

    float max_error_naive = 0.0f;
    float max_error_optimized = 0.0f;
    for (int i = 0; i < N; ++i) {
        max_error_naive = std::max(max_error_naive, std::fabs(h_output_naive[i] - h_output_cpu[i]));
        max_error_optimized = std::max(max_error_optimized, std::fabs(h_output_optimized[i] - h_output_cpu[i]));
    }

    std::cout << "Naive GPU time: " << naive_time << " ms\n";
    std::cout << "Optimized GPU time: " << optimized_time << " ms\n";
    std::cout << "Naive max error vs CPU: " << max_error_naive << "\n";
    std::cout << "Optimized max error vs CPU: " << max_error_optimized << "\n";
    std::cout << "Optimized output[0]: " << h_output_optimized[0] << std::endl;

    return 0;
}
