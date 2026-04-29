# AGENTS.md (Stage 1 - CUDA)

## 🎯 Goal

Learn CUDA fundamentals through implementing core kernels:

* GEMM
* reduction
* softmax

---

## 📌 Requirements

For EACH kernel:

1. Implement naive version first

2. Then optimize:

   * shared memory
   * memory coalescing
   * reduce global memory access

3. Provide:

   * correctness check (vs CPU)
   * benchmark

---

## ⚙️ CUDA Best Practices

* Use appropriate block/grid size
* Avoid uncoalesced memory access
* Minimize global memory usage
* Use shared memory when beneficial

---

## 🧠 Development Strategy

For each kernel:

Step 1:
Explain computation and memory pattern

Step 2:
Write naive kernel

Step 3:
Profile bottleneck (memory vs compute)

Step 4:
Optimize

---

## ❗ DO NOT

* Do NOT jump directly to optimized version
* Do NOT write overly complex kernels initially
* Do NOT skip explanation

---

## 📍 Current Task (Update This)

Implement redution
