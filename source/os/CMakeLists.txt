# =============================================================================
#                       rtos模块 (os)
# =============================================================================

#---------------------------- 引入标准外设驱动 ---------------------------------
# 进入 freertos20210700 子目录，其中的 CMakeLists.txt 负责编译所有外设驱动源文件
# 并生成一个对象库 (OBJECT library)，命名如 module_freertos
add_subdirectory(freertos20210700)

#---------------------------- 聚合为统一静态库 ---------------------------------
# 创建一个静态库 project_os，它本身不包含源文件，仅用作聚合层
# 这样应用层只需链接 project_os，就能获得整个标准外设驱动的功能
add_library(project_os STATIC)

# 将模块对象库链接（合并）进 project_os
# PUBLIC 意味着依赖 project_os 的目标也将自动获得驱动库的头文件路径等属性
# 【关键前提】module_freertos 必须是一个 OBJECT 库，否则它的目标文件不会被合并，
#           最终 project_os 将是一个空的静态库，并可能触发 CMake 错误
target_link_libraries(project_os
    PUBLIC
        module_freertos
)