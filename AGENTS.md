# AGENTS.md

## 🎯 Project Goal

This repository is a **learning-driven AI Infrastructure project**, focused on building a **high-performance LLM inference engine** step by step.

The goal is NOT just correctness, but:

* Performance (GPU / CUDA optimization)
* System design (runtime, batching, KV cache)
* Production-style code structure

---

## 🧭 Development Stages

### Stage 1: CUDA Fundamentals

Focus:

* GEMM
* reduction
* softmax

Requirements:

* Implement naive version first
* Then optimize using shared memory
* Add benchmarks comparing versions

---

### Stage 2: Attention Mechanism

Focus:

* QK^T
* softmax
* attention(Q,K,V)

Requirements:

* Start with naive CUDA implementation
* Then optimize memory access
* Try kernel fusion if possible

---

### Stage 3: Inference Runtime

Focus:

* Tensor abstraction
* Operator system
* Execution engine

Requirements:

* Modular C++ design
* Clear separation of concerns

---

### Stage 4: System Optimization

Focus:

* KV cache
* dynamic batching
* scheduler

---

## ⚙️ Coding Guidelines

* Language: C++17 + CUDA
* Write clean, modular, readable code
* Avoid unnecessary abstractions
* Always explain performance-related decisions

---

## 🚀 Performance Requirements

For every kernel:

* Provide a naive baseline
* Provide an optimized version
* Include benchmark results

---

## 🧠 How to Work (IMPORTANT)

When implementing a feature:

1. First explain the approach (NO code)
2. Then implement naive version
3. Then optimize step by step
4. Then provide performance analysis and benchmark
5. Then analyze bottleneck

---

## ❗ What NOT to do

* Do NOT generate overly complex code at once
* Do NOT skip explanation
* Do NOT ignore performance considerations
* DO NOT skip baseline implementation

---

## ✅ Expected Output

Every task should include:

* Code
* Explanation
* Benchmark (if applicable)

---

## 📌 Current Stage

[Update this manually]

Stage 1: CUDA Fundamentals
