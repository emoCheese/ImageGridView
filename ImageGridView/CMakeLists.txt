# ImageGridView/CMakeLists.txt
# 图片网格 QML 组件库（可作为 CMake 子项目引入）
#
# 外部项目使用：
#   add_subdirectory(path/to/ImageGridView)
#   target_link_libraries(MyApp PRIVATE ImageGridView)
#
# QML 中使用：
#   import ImageGridView
#   ImageGridView { ... }
cmake_minimum_required(VERSION 3.16)

project(ImageGridView VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

qt_standard_project_setup(REQUIRES 6.8)


find_package(Qt6 REQUIRED COMPONENTS Quick Gui)

qt_add_qml_module(${PROJECT_NAME}
    URI ${PROJECT_NAME}
    VERSION 1.0
    SOURCES
        IImageSource.h
        FolderImageSource.h
        FolderImageSource.cpp
        ImageGridModel.h
        ImageGridModel.cpp
    QML_FILES
        ImageGridView.qml
)

# FolderImageSource 使用 QImageReader 检测实际分辨率，需要 Qt6::Gui
target_link_libraries(${PROJECT_NAME} PRIVATE Qt6::Quick Qt6::Gui)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(${PROJECT_NAME} PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appuntitled
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

include(GNUInstallDirs)
install(TARGETS ${PROJECT_NAME}
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
