cmake_minimum_required(VERSION 3.18)
project(my_mini_ai_infra LANGUAGES CXX CUDA)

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

message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")
message(STATUS "Root source dir: ${CMAKE_CURRENT_SOURCE_DIR}")
message(STATUS "Root binary dir: ${CMAKE_CURRENT_BINARY_DIR}")
message(STATUS "Executables will be under: ${CMAKE_RUNTIME_OUTPUT_DIRECTORY}")

if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    add_compile_options(-g -O0)
    add_compile_options("$<$<COMPILE_LANGUAGE:CUDA>:-G>")
elseif(CMAKE_BUILD_TYPE STREQUAL "Release")
    add_compile_options(-O3)
endif()

function(add_optional_stage stage_dir)
    if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/${stage_dir}/CMakeLists.txt")
        message(STATUS "Registering stage: ${stage_dir}")
        add_subdirectory(${stage_dir})
    else()
        message(STATUS "Skipping stage: ${stage_dir} (no CMakeLists.txt yet)")
    endif()
endfunction()

add_optional_stage(stage1_cuda)
add_optional_stage(stage2_attention)
add_optional_stage(stage3_runtime)
add_optional_stage(stage4_system)
