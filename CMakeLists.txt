# =============================================================================
#                        STM32F103 工程顶层 CMake 配置
# =============================================================================

#---------------------------- 基础配置 ----------------------------------------
# 声明最低 CMake 版本，确保所有用到的特性都能被支持
cmake_minimum_required(VERSION 3.16)

# 设置交叉编译工具链文件（通常在 build 目录下或项目根目录）
# CACHE FILEPATH 允许在命令行或 CMake GUI 中覆盖该变量
set(CMAKE_TOOLCHAIN_FILE "${CMAKE_SOURCE_DIR}/build/toolchain.cmake" CACHE FILEPATH "Toolchain")

# 项目名称、语言（C 和汇编，因为 STM32 启动文件往往是 .s 汇编）
project(stm32Project LANGUAGES C ASM)

#---------------------------- C 语言标准配置 ----------------------------------
# 使用 C11 标准，且要求编译器强制遵守（不允许降级）
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
# 禁用 GNU 扩展，使代码更具可移植性
set(CMAKE_C_EXTENSIONS OFF)

#---------------------------- 芯片及库定义 ------------------------------------
# 通过全局宏定义，启用标准外设库并指定芯片密度（中等容量）
# STM32F10X_MD 会触发 stm32f10x.h 中的条件编译，选择对应的外设地址等
# USE_STDPERIPH_DRIVER 用于包含标准外设库驱动文件
add_compile_definitions(
    STM32F10X_MD
    USE_STDPERIPH_DRIVER
)

#---------------------------- 全局编译选项 ------------------------------------
# -mcpu=cortex-m3          : 指定 ARM Cortex-M3 核心
# -mthumb                  : 生成 Thumb 指令集（Cortex-M 仅支持 Thumb）
# -mfloat-abi=soft         : 使用软件浮点 ABI（无 FPU）
# -Wall -Wextra -Wpedantic : 启用大量警告，帮助发现潜在问题
# -ffunction-sections      : 每个函数放到独立的段，链接时可进行垃圾回收
# -fdata-sections          : 每个全局变量放到独立的段
# -O0                      : 关闭优化，便于调试
# -g3                      : 生成最详细的调试信息（包括宏定义）
add_compile_options(
    -mcpu=cortex-m3
    -mthumb
    -mfloat-abi=soft
    -Wall
    -Wextra
    -Wpedantic
    -ffunction-sections
    -fdata-sections
    -O0
    -g3
)

#---------------------------- 全局头文件目录 ----------------------------------
# 这些目录会被所有目标（库、可执行文件）继承
# 包含应用层头文件、CMSIS 核心头文件、标准外设库头文件、os头文件
include_directories(
    ${PROJECT_SOURCE_DIR}/source/config
    ${PROJECT_SOURCE_DIR}/source/product/app/include
    ${PROJECT_SOURCE_DIR}/source/core/cm3/include
    ${PROJECT_SOURCE_DIR}/source/libs/std_periph_driver/include
    ${PROJECT_SOURCE_DIR}/source/os/freertos20210700/include
    ${PROJECT_SOURCE_DIR}/source/os/freertos20210700/portable/GCC/ARM_CM3
)

#---------------------------- 子目录引导 --------------------------------------
# 分别添加三个子模块：
#   product : 应用层，通常包含 main.c 和可执行文件的生成
#   core    : 芯片核心支持，包含启动文件、中断向量表等
#   libs    : 库文件，例如标准外设驱动、第三方组件
#   os      : os文件，例如freertos
add_subdirectory(${PROJECT_SOURCE_DIR}/source/product)
add_subdirectory(${PROJECT_SOURCE_DIR}/source/core)
add_subdirectory(${PROJECT_SOURCE_DIR}/source/libs)
add_subdirectory(${PROJECT_SOURCE_DIR}/source/os)