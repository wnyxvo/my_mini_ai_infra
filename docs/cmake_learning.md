# 基础

1. 基础配置

```cmake
cmake_minimum_required(VERSION 3.18)
```

+ 指定 CMake 最低版本
+ 如果系统中 CMake 版本低于 3.18，会报错
+ 建议与开发环境保持一致

```cmake
project(stage1_cuda LANGUAGES CXX CUDA)
```

+ stage1_cuda：项目名称
+ LANGUAGES：指定项目使用的编程语言
  + CXX：C++
  + CUDA：CUDA（NVIDIA GPU 编程）

这会自动设置以下变量：

```cmake
${PROJECT_NAME} = "stage1_cuda"
${PROJECT_SOURCE_DIR} = 项目根目录
${PROJECT_BINARY_DIR} = 构建目录
${CMAKE_CXX_COMPILER} = C++编译器
${CMAKE_CUDA_COMPILER} = CUDA编译器
```

2. 编译器标准设置

```cmake
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CUDA_STANDARD 17)
```

+ set：设置变量
+ CMAKE_CXX_STANDARD：C++语言标准
+ CMAKE_CUDA_STANDARD：CUDA使用的C++标准
+ 17 对应 C++17 标准

3. CUDA 工具包查找

```cmake
find_package(CUDAToolkit REQUIRED)
```

+ find_package：查找系统已安装的包
+ CUDAToolkit：CUDA 工具包
+ REQUIRED：必需，如果找不到会报错

5. 创建可执行文件

```cmake
add_executable(<target_name>
    [WIN32] [MACOSX_BUNDLE]
    [EXCLUDE_FROM_ALL]
    source1 [source2 ...]
)
```

+ <target_name>：生成的可执行文件名
+ 自动添加平台相关后缀（Linux：无，Windows：.exe）
+ 可以混合 C++(.cpp) 和 CUDA(.cu) 文件

6. 目标链接和包含目录

```cmake
target_link_libraries(bench_softmax PRIVATE CUDA::cudart)
```

+ target_link_libraries：为目标链接库
+ bench_softmax：目标名
+ PRIVATE：可见性修饰符
  + PUBLIC：目标和依赖目标都能用
  + PRIVATE：只有目标自己能用
  + INTERFACE：只有依赖目标能用
+ CUDA::cudart：CUDA 运行时库的导入目标

```cmake
target_include_directories(bench_softmax PRIVATE ${CUDAToolkit_INCLUDE_DIRS})
```

+ 为特定目标添加包含目录
+ 比 include_directories更好，因为它有作用域

7. set_target_properties 和 PROPERTIES

```cmake
set_target_properties(bench_softmax PROPERTIES
    CUDA_SEPARABLE_COMPILATION ON
)
```

```cmake
set_target_properties(target1 [target2 ...]
    PROPERTIES
    property1 value1
    property2 value2
    ...
)
```

PROPERTIES关键字：

+ 后面跟着属性名-值对
+ 每个属性影响目标的行为
+ 可以一次设置多个属性

CUDA_SEPARABLE_COMPILATION ON详解：

+ 什么是可分离编译？
  + 传统 CUDA：设备代码在链接时编译
  + 可分离编译：设备代码在编译阶段独立编译
  + 类似 C++ 的分离编译模式
+ 优点：
  + 增量编译更快：只重新编译修改的文件
  + 支持设备代码动态加载
  + 可以创建静态库包含设备代码
+ 缺点：
  + 链接时间可能稍长
  + 需要更多中间文件

工作流程对比：

```bash
# 传统编译
.cu → 设备代码 → 链接时编译 → 可执行文件
                ↓
               .o 文件包含主机代码，设备代码等待链接

# 可分离编译
.cu → 单独编译设备代码 → 设备 .o
     → 编译主机代码 → 主机 .o
     → 链接 → 可执行文件
```

其他有用的 CUDA 属性:

```cmake
set_target_properties(bench_softmax PROPERTIES
    CUDA_SEPARABLE_COMPILATION ON
    CUDA_RESOLVE_DEVICE_SYMBOLS ON      # 解析设备符号
    CUDA_STANDARD_REQUIRED ON           # 强制使用指定标准
    CUDA_ARCHITECTURES "75;80;86"       # 目标 GPU 架构
    CUDA_RUNTIME_LIBRARY "Shared"       # 链接共享 CUDA 运行时
    POSITION_INDEPENDENT_CODE ON        # 生成位置无关代码
)
```

# 构建流程

## 1. 配置阶段

cmake -S stage1_cuda -B build/stage1_cuda

+ -S stage1_cuda: 指定源码目录为 stage1_cuda
+ -B build/stage1_cuda: 指定构建目录
+ 这会在 build/stage1_cuda 生成 Makefile 等构建文件

## 2. 编译阶段

cmake --build build/stage1_cuda -j

+ --build: 执行构建
+ -j: 并行编译（使用所有可用核心）

## 3. 运行

./build/stage1_cuda/bench_softmax