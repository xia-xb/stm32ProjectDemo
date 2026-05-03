# =============================================================================
#                       库聚合模块 (libs)
# =============================================================================

#---------------------------- 引入标准外设驱动 ---------------------------------
# 进入 std_periph_driver 子目录，其中的 CMakeLists.txt 负责编译所有外设驱动源文件
# 并生成一个对象库 (OBJECT library)，命名如 module_stdperiphdriver
add_subdirectory(std_periph_driver)

#---------------------------- 聚合为统一静态库 ---------------------------------
# 创建一个静态库 project_lib，它本身不包含源文件，仅用作聚合层
# 这样应用层只需链接 project_lib，就能获得整个标准外设驱动的功能
add_library(project_lib STATIC)

# 将模块对象库链接（合并）进 project_lib
# PUBLIC 意味着依赖 project_lib 的目标也将自动获得驱动库的头文件路径等属性
# 【关键前提】module_stdperiphdriver 必须是一个 OBJECT 库，否则它的目标文件不会被合并，
#           最终 project_lib 将是一个空的静态库，并可能触发 CMake 错误
target_link_libraries(project_lib
    PUBLIC
        module_stdperiphdriver
)