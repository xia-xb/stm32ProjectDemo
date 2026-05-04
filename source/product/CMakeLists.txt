# =============================================================================
#                       可执行文件生成与后期处理
# =============================================================================

# -------------------------- 收集源文件 --------------------------------------
# 使用通配符收集 app/src 目录下所有的 .c 文件
# 注意：GLOB 不会在新增/删除文件时自动重新运行 CMake，仅用于小型或固定项目
# 如果文件变动，需要手动重新 cmake 或使用 CONFIGURE_DEPENDS（CMake 3.12+）
file(GLOB SOURCES
    "app/src/*.c"
)

# -------------------------- 创建可执行文件 ----------------------------------
# 这里的 ${PROJECT_NAME} 继承自顶层的 project() 命令中设置的名称 "stm32Project"
# ${SOURCES} 包含上一步收集到的所有源文件
add_executable(${PROJECT_NAME}
    ${SOURCES}
)

# -------------------------- 链接库 ------------------------------------------
# 将主外设库 (project_lib) 和核心启动/系统文件 (project_core)/os文件 (project_os) 链接到可执行文件
# PRIVATE 表示这些库仅用于当前目标，不传递给依赖它的其他目标
# （此处没有其他目标依赖 app，因此 PRIVATE 和 PUBLIC 效果一样）
target_link_libraries(${PROJECT_NAME} PRIVATE
    project_lib
    project_core
    project_os
)

# -------------------------- 链接器选项 --------------------------------------
target_link_options(${PROJECT_NAME}
    PRIVATE
        -mcpu=cortex-m3          # 确保链接时使用正确的 ARM 架构
        -mthumb                  # Thumb 模式，Cortex-M 系列必须
        -mfloat-abi=soft         # 软件浮点 ABI（Cortex-M3 无硬件浮点）
        --specs=nano.specs       # 使用精简的 newlib-nano 库（减小代码尺寸）
        --specs=nosys.specs      # 提供空的系统调用实现（如 _write, _sbrk）
        -Wl,--gc-sections        # 链接时垃圾回收，删除未使用的函数/数据段，减小体积
        -Wl,-Map=${PROJECT_NAME}.map   # 生成 map 文件，便于分析内存布局
        -T ${CMAKE_SOURCE_DIR}/build/stm32f103c8t6.ld  # 指定链接脚本（注意路径）
)

# 注意：如果使用较新版的 arm-none-eabi-gcc（>= 9.x），以上两个 --specs 可能引发
# "attempt to rename spec" 冲突。若遇到该错误，请改用：
#   --specs=nano.specs -lnosys
# 或手动提供系统调用桩（写一个 syscalls.c 并去掉 -lnosys / --specs=nosys.specs）

# -------------------------- 后期构建步骤 ------------------------------------
# 在可执行文件构建完成后，自动执行以下命令生成附加文件：
# 1. 生成 hex 文件（Intel Hex 格式），用于烧录器
# 2. 生成 bin 文件（纯二进制），用于某些烧录工具或 OTA
# 3. 生成反汇编文件（带源代码，如果开启了 -g），用于调试分析
# 4. 生成符号表，查看所有函数和变量地址
# 5. 输出各段大小（text/data/bss），用于检查资源占用
# 6. 将生成的文件复制到 output 目录下，方便打包发布
add_custom_command(TARGET ${PROJECT_NAME} POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O ihex $<TARGET_FILE:${PROJECT_NAME}> ${PROJECT_NAME}.hex
    COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:${PROJECT_NAME}> ${PROJECT_NAME}.bin
    COMMAND ${CMAKE_OBJDUMP} -d -S $<TARGET_FILE:${PROJECT_NAME}> > ${PROJECT_NAME}.asm
    COMMAND ${CMAKE_OBJDUMP} -t $<TARGET_FILE:${PROJECT_NAME}> > ${PROJECT_NAME}.sym
    COMMAND ${CMAKE_SIZE} $<TARGET_FILE:${PROJECT_NAME}>

    # 复制产物到统一的 output 目录（需确保该目录已存在，或使用 cmake -E 自动创建）
    COMMAND ${CMAKE_COMMAND} -E copy $<TARGET_FILE:${PROJECT_NAME}> ${CMAKE_SOURCE_DIR}/output/
    COMMAND ${CMAKE_COMMAND} -E copy ${PROJECT_NAME}.hex ${CMAKE_SOURCE_DIR}/output/
    COMMAND ${CMAKE_COMMAND} -E copy ${PROJECT_NAME}.bin ${CMAKE_SOURCE_DIR}/output/
    COMMAND ${CMAKE_COMMAND} -E copy ${PROJECT_NAME}.asm ${CMAKE_SOURCE_DIR}/output/
    COMMAND ${CMAKE_COMMAND} -E copy ${PROJECT_NAME}.sym ${CMAKE_SOURCE_DIR}/output/
)