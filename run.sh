#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAGE_NAME="${1:-stage1_cuda}"
TARGET_NAME="${2:-bench_softmax}"
BUILD_TYPE="${3:-Release}"

BUILD_DIR="${SCRIPT_DIR}/build"
EXECUTABLE="${BUILD_DIR}/bin/${STAGE_NAME}/${TARGET_NAME}"

if [ "${TARGET_NAME}" = "list" ]; then
    if [ "${STAGE_NAME}" = "all" ]; then
        echo "Built executables under ${BUILD_DIR}/bin:"
        find "${BUILD_DIR}/bin" -maxdepth 2 -type f | sort
    else
        echo "Built executables under ${BUILD_DIR}/bin/${STAGE_NAME}:"
        find "${BUILD_DIR}/bin/${STAGE_NAME}" -maxdepth 1 -type f | sort
    fi
    exit 0
fi

if [ ! -f "${EXECUTABLE}" ]; then
    echo "Error: ${EXECUTABLE} not found!"
    echo "Please build first: ./build.sh ${STAGE_NAME} ${TARGET_NAME} ${BUILD_TYPE}"
    exit 1
fi

echo "Running ${EXECUTABLE}..."
echo "===================================="
"${EXECUTABLE}"
echo "===================================="
