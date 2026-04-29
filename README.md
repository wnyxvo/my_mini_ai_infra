# my_mini_ai_infra

当前仓库处于施工状态。

目前先记录统一编译流程的使用方法，方便后续继续扩展多个 stage 和每个 stage 下的多个子任务。

## clangd

这个项目现在可以直接配合 `clangd` 使用。

当前已做的适配：

- `build.sh` 会自动开启 `CMAKE_EXPORT_COMPILE_COMMANDS=ON`
- 构建后会在项目根目录维护 `compile_commands.json` 软链接
- 根目录提供了 `.clangd` 基础配置
- `.vscode/extensions.json` 中增加了 `clangd` 插件推荐

推荐使用方式：

```bash
./build.sh stage1_cuda bench_softmax Release
```

执行后，项目根目录会有：

```bash
compile_commands.json
```

这时大多数编辑器里的 `clangd` 就可以直接工作了。

说明：

- 对 `.cpp` / `.h` 文件，`clangd` 支持通常比较稳定
- 对 `.cu` / `.cuh` 文件，也可以辅助跳转和诊断，但 CUDA 文件的体验通常不如纯 C++
- 如果你后面新增了 stage 或 target，重新执行一次 `./build.sh ...` 即可刷新编译数据库

## 当前编译系统说明

现在仓库使用根目录统一管理的 CMake 结构：

- 根目录 [CMakeLists.txt](CMakeLists.txt) 负责统一注册各个 stage
- 根目录 [build.sh](build.sh) 负责选择 stage、target、build type
- 根目录 [run.sh](run.sh) 负责运行已构建的可执行文件

当前已经接入的 stage：

- `stage1_cuda`

尚未接入根构建系统的 stage：

- `stage2_attention`
- `stage3_runtime`
- `stage4_system`

这些 stage 目录目前还没有自己的 `CMakeLists.txt`，所以根目录构建时会自动跳过，不会影响现有流程。

## 常用命令

### 1. 查看某个 stage 有哪些可编译目标

```bash
./build.sh stage1_cuda list
```

### 2. 编译某个 stage 的某个目标

```bash
./build.sh stage1_cuda bench_softmax Release
```

参数含义：

- 第 1 个参数：`stage`，例如 `stage1_cuda`
- 第 2 个参数：`target`，例如 `bench_softmax`
- 第 3 个参数：构建类型，常用 `Release` 或 `Debug`

### 3. 编译某个 stage 下的全部目标

```bash
./build.sh stage1_cuda all Release
```

### 4. 编译当前仓库中所有已接入的 stage

```bash
./build.sh all all Release
```

注意：

- 这里只有“已接入根 CMake 的 stage”会被编译
- 当前实际只有 `stage1_cuda` 会参与构建

### 5. 查看某个 stage 已生成的可执行文件

```bash
./run.sh stage1_cuda list
```

### 6. 运行某个目标

```bash
./run.sh stage1_cuda bench_softmax
```

## 产物目录约定

编译后的可执行文件统一放在：

```bash
build/bin/<stage>/<target>
```

例如：

```bash
build/bin/stage1_cuda/bench_softmax
```

## 后续新增 stage 时，怎么告诉我

如果后面你想开始接入 `stage2_attention`、`stage3_runtime` 或 `stage4_system`，你可以直接像下面这样告诉我：

```text
帮我把 stage2_attention 接入根目录构建系统
```

或者更具体一点：

```text
帮我给 stage2_attention 增加 CMakeLists，并接入一个目标 bench_attention
源码在 stage2_attention/attention/attention.cu
benchmark 在 stage2_attention/benchmarks/bench_attention.cpp
```

如果你已经想好了 stage 内部结构，也可以直接告诉我：

- stage 名称
- target 名称
- 对应的 `.cu` / `.cpp` 文件路径
- 是否需要 `bench_xxx` 可执行文件

我就可以按你当前这套统一编译结构继续往下接，不需要重做脚本体系。
