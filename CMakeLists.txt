cmake_minimum_required(VERSION 3.16)

project(ImageGridView VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 生成 compile_commands.json
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(Qt6 REQUIRED COMPONENTS Quick Gui)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(app${PROJECT_NAME}
    main.cpp
    FolderImageSource.cpp
    ImageGridModel.cpp
)

qt_add_qml_module(app${PROJECT_NAME}
    URI ${PROJECT_NAME}
    SOURCES
        IImageSource.h
        FolderImageSource.h
        FolderImageSource.cpp
        ImageGridModel.h
        ImageGridModel.cpp
    QML_FILES
        Main.qml
        ImageGridView.qml
)

set_target_properties(app${PROJECT_NAME} PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(app${PROJECT_NAME}
    PRIVATE Qt6::Quick
)

# 复制测试图片到构建目录
add_custom_target(copy_assets ALL
    COMMAND ${CMAKE_COMMAND} -E copy_directory
    ${CMAKE_SOURCE_DIR}/assets
    ${CMAKE_BINARY_DIR}/assets
)
add_dependencies(app${PROJECT_NAME} copy_assets)

include(GNUInstallDirs)
install(TARGETS app${PROJECT_NAME}
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
