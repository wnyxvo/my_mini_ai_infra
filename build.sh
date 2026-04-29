#!/bin/bash
set -e

# 获取脚本所在目录的绝对路径
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 命令行参数
STAGE_NAME="${1:-stage1_cuda}"
TARGET_NAME="${2:-all}"
BUILD_TYPE="${3:-Release}"

# 路径设置
ROOT_CMAKE="${SCRIPT_DIR}/CMakeLists.txt"
BUILD_DIR="${SCRIPT_DIR}/build"

# 检查根目录 CMakeLists.txt 是否存在
if [ ! -f "${ROOT_CMAKE}" ]; then
    echo "Error: root CMakeLists.txt not found: ${ROOT_CMAKE}"
    exit 1
fi

echo "===================================="
echo "Building stage: ${STAGE_NAME}"
echo "Target: ${TARGET_NAME}"
echo "Build type: ${BUILD_TYPE}"
echo "Project dir: ${SCRIPT_DIR}"
echo "Build dir: ${BUILD_DIR}"
echo "===================================="

mkdir -p "${BUILD_DIR}"

cmake -S "${SCRIPT_DIR}" -B "${BUILD_DIR}" \    # -S: source directory, -B: build directory
    -DCMAKE_BUILD_TYPE="${BUILD_TYPE}" \        # 设置构建类型（Release/Debug）
    -DCMAKE_CUDA_ARCHITECTURES="75;80;86" \     # 设置 CUDA 架构（根据需要调整）
    -DCMAKE_EXPORT_COMPILE_COMMANDS=ON          # 生成 compile_commands.json 以供代码分析工具使用

# 创建 compile_commands.json 的符号链接，方便 IDE 和代码分析工具使用
if [ -f "${BUILD_DIR}/compile_commands.json" ]; then
    ln -sfn "${BUILD_DIR}/compile_commands.json" "${SCRIPT_DIR}/compile_commands.json"
fi

# 列出可用的构建目标
if [ "${TARGET_NAME}" = "list" ]; then
    if [ "${STAGE_NAME}" = "all" ]; then
        cmake --build "${BUILD_DIR}" --target help
    else
        cmake --build "${BUILD_DIR}" --target help | grep -E "(${STAGE_NAME}__|run_${STAGE_NAME}__|^The following)"
    fi
    exit 0
fi

# 根据用户输入的 stage 和 target 构建对应的目标
# 1. 如果 stage 和 target 都是 "all"，则构建所有目标
# 2. 如果 stage 是具体的名称但 target 是 "all"，则构建该 stage 下的所有目标
# 3. 如果 stage 和 target 都是具体的名称，则构建对应的目标（如果 stage 是 "all"，则直接使用 target 作为构建目标；否则构建 stage__target）
if [ "${STAGE_NAME}" = "all" ] && [ "${TARGET_NAME}" = "all" ]; then
    cmake --build "${BUILD_DIR}" -j"$(nproc)"
elif [ "${STAGE_NAME}" != "all" ] && [ "${TARGET_NAME}" = "all" ]; then
    cmake --build "${BUILD_DIR}" --target "${STAGE_NAME}" -j"$(nproc)"
else
    if [ "${STAGE_NAME}" = "all" ]; then
        BUILD_TARGET="${TARGET_NAME}"
    else
        BUILD_TARGET="${STAGE_NAME}__${TARGET_NAME}"
    fi

    cmake --build "${BUILD_DIR}" --target "${BUILD_TARGET}" -j"$(nproc)"
fi

echo "===================================="
echo "Build completed"
echo "Artifacts: ${BUILD_DIR}/bin"
echo "Compile database: ${SCRIPT_DIR}/compile_commands.json"
echo "Run example: ./run.sh ${STAGE_NAME} <target> ${BUILD_TYPE}"
echo "===================================="
