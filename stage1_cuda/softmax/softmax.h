#pragma once

void softmax_cpu(float* input, float* output, int N);

void softmax_gpu_naive(float* d_input, float* d_output, int N);
void softmax_gpu_optimized(float* d_input, float* d_output, int N);
void softmax_gpu(float* d_input, float* d_output, int N);
