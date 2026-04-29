cmake_minimum_required(VERSION 3.18)

# 只有在直接构建 stage1_cuda 时才设置项目名称和全局属性，作为被 add_subdirectory 引入时则不重复设置
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    project(stage1_cuda LANGUAGES CXX CUDA)

    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CUDA_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)
    set(CMAKE_CUDA_STANDARD_REQUIRED ON)

    if(NOT CMAKE_BUILD_TYPE)
        set(CMAKE_BUILD_TYPE "Release")
    endif()

    find_package(CUDAToolkit REQUIRED)

    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
    set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
    set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
endif()

set(STAGE1_CUDA_NAME stage1_cuda)

message(STATUS "Configuring stage: ${STAGE1_CUDA_NAME}")
message(STATUS "Stage source dir: ${CMAKE_CURRENT_SOURCE_DIR}")
message(STATUS "Stage binary dir: ${CMAKE_CURRENT_BINARY_DIR}")

function(add_stage1_benchmark target_name benchmark_source kernel_source)
    # 添加前缀以区分不同阶段的目标，避免命名冲突
    # 例如，bench_softmax 在 stage1_cuda 中会被命名为 stage1_cuda__bench_softmax
    set(full_target "${STAGE1_CUDA_NAME}__${target_name}")

    add_executable(${full_target}
        ${benchmark_source}
        ${kernel_source}
    )

    target_include_directories(${full_target} PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/include
        ${CMAKE_CURRENT_SOURCE_DIR}/utils
        ${CUDAToolkit_INCLUDE_DIRS}
    )

    target_link_libraries(${full_target} PRIVATE CUDA::cudart)

    set_target_properties(${full_target} PROPERTIES
        CUDA_SEPARABLE_COMPILATION ON
        OUTPUT_NAME ${target_name}
        RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin/${STAGE1_CUDA_NAME}
    )

    add_custom_target(run_${full_target}
        COMMAND ${CMAKE_BINARY_DIR}/bin/${STAGE1_CUDA_NAME}/${target_name}
        DEPENDS ${full_target}
        COMMENT "Running ${full_target}"
    )

    set_property(GLOBAL APPEND PROPERTY STAGE1_CUDA_REGISTERED_TARGETS ${full_target})
endfunction()

add_stage1_benchmark(
    bench_softmax
    benchmarks/bench_softmax.cpp
    softmax/softmax.cu
)

# Add future Stage 1 tasks here:
# add_stage1_benchmark(bench_reduction benchmarks/bench_reduction.cpp reduction/reduction.cu)
# add_stage1_benchmark(bench_gemm benchmarks/bench_gemm.cpp gemm/gemm.cu)

get_property(stage1_cuda_targets GLOBAL PROPERTY STAGE1_CUDA_REGISTERED_TARGETS)

if(stage1_cuda_targets)
    add_custom_target(${STAGE1_CUDA_NAME} DEPENDS ${stage1_cuda_targets})

    install(TARGETS ${stage1_cuda_targets}
        RUNTIME DESTINATION bin/${STAGE1_CUDA_NAME}
        LIBRARY DESTINATION lib
        ARCHIVE DESTINATION lib
    )
endif()

install(DIRECTORY include/
    DESTINATION include
    FILES_MATCHING PATTERN "*.h" PATTERN "*.hpp"
)
