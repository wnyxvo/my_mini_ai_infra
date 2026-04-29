#include "softmax.h"
#include <cuda_runtime.h>
#include <math.h>

__global__ void softmax_naive_kernel(const float* input, float* output, int N) {
    int i = threadIdx.x;

    if (i >= N) return;

    float sum = 0.0f;

    for (int j = 0; j < N; j++) {
        sum += expf(input[j]);
    }

    output[i] = expf(input[i]) / sum;
}

__global__ void softmax_shared_kernel(const float* input, float* output, int N) {
    extern __shared__ float shared_buffer[];
    float* shared_values = shared_buffer;
    float* reduction_buffer = shared_buffer + N;

    int tid = threadIdx.x;

    if (tid < N) {
        shared_values[tid] = input[tid];
    }
    __syncthreads();

    float local_max = -INFINITY;
    if (tid < N) {
        local_max = shared_values[tid];
    }
    reduction_buffer[tid] = local_max;
    __syncthreads();

    for (int stride = blockDim.x / 2; stride > 0; stride >>= 1) {
        if (tid < stride) {
            reduction_buffer[tid] = fmaxf(reduction_buffer[tid], reduction_buffer[tid + stride]);
        }
        __syncthreads();
    }

    float max_value = reduction_buffer[0];

    float local_exp = 0.0f;
    if (tid < N) {
        local_exp = expf(shared_values[tid] - max_value);
        shared_values[tid] = local_exp;
    }
    reduction_buffer[tid] = local_exp;
    __syncthreads();

    for (int stride = blockDim.x / 2; stride > 0; stride >>= 1) {
        if (tid < stride) {
            reduction_buffer[tid] += reduction_buffer[tid + stride];
        }
        __syncthreads();
    }

    if (tid < N) {
        output[tid] = shared_values[tid] / reduction_buffer[0];
    }
}

void softmax_gpu_naive(float* d_input, float* d_output, int N) {
    softmax_naive_kernel<<<1, N>>>(d_input, d_output, N);
}

void softmax_gpu_optimized(float* d_input, float* d_output, int N) {
    if (N <= 0) {
        return;
    }

    int threads = 1;
    while (threads < N) {
        threads <<= 1;
    }

    if (threads > 1024) {
        softmax_gpu_naive(d_input, d_output, N);
        return;
    }

    size_t shared_mem_bytes = static_cast<size_t>(2 * N) * sizeof(float);
    softmax_shared_kernel<<<1, threads, shared_mem_bytes>>>(d_input, d_output, N);
}

void softmax_gpu(float* d_input, float* d_output, int N) {
    softmax_gpu_optimized(d_input, d_output, N);
}

void softmax_cpu(float* input, float* output, int N) {
    float sum = 0;
    for (int i = 0; i < N; i++) sum += expf(input[i]);

    for (int i = 0; i < N; i++) {
        output[i] = expf(input[i]) / sum;
    }
}
