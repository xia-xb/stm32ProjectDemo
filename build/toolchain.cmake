# =============================================================================
#                       ARM 交叉编译工具链配置文件
# =============================================================================

#---------------------------- 目标系统定义 ------------------------------------
# 设置目标系统为 Generic，表示这是一个裸机或无操作系统的平台
set(CMAKE_SYSTEM_NAME Generic)
# 目标处理器架构为 ARM
set(CMAKE_SYSTEM_PROCESSOR arm)

#---------------------------- 强制编译器检测 ----------------------------------
# 禁止 CMake 在配置阶段自动尝试编译测试程序（因为交叉编译时无法运行）
# 如果设置为 TRUE，CMake 将跳过编译器工作检测，直接使用指定的工具链
set(CMAKE_C_COMPILER_FORCED      TRUE)
set(CMAKE_CXX_COMPILER_FORCED    TRUE)
# 告诉 CMake 在进行编译检测时采用静态链接（避免缺失运行时库的报错）
set(CMAKE_TRY_COMPILE_CONFIGURATION STATIC)

#---------------------------- 工具链可执行文件路径 ----------------------------
# 指定 ARM 裸机交叉编译器、汇编器、以及二进制工具链的完整路径
# 这些变量会覆盖 CMake 自动检测的编译器，确保使用正确的 arm-none-eabi 工具链

# C 编译器
set(CMAKE_C_COMPILER D:/Programme/embedded/arm-gcc/bin/arm-none-eabi-gcc.exe)
# C++ 编译器
set(CMAKE_CXX_COMPILER D:/Programme/embedded/arm-gcc/bin/arm-none-eabi-g++.exe)
# 汇编编译器（通常复用 gcc，因为它能自动调用 assembler）
set(CMAKE_ASM_COMPILER D:/Programme/embedded/arm-gcc/bin/arm-none-eabi-gcc.exe)

# 二进制文件生成工具
# objcopy：用于生成 hex/bin 文件
set(CMAKE_OBJCOPY D:/Programme/embedded/arm-gcc/bin/arm-none-eabi-objcopy.exe)
# objdump：用于反汇编
set(CMAKE_OBJDUMP D:/Programme/embedded/arm-gcc/bin/arm-none-eabi-objdump.exe)
# size：用于查看段大小
set(CMAKE_SIZE D:/Programme/embedded/arm-gcc/bin/arm-none-eabi-size.exe)