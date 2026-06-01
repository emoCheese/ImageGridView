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

find_package(Qt6 REQUIRED COMPONENTS Quick Gui)

qt_add_qml_module(ImageGridView
    URI ImageGridView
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
target_link_libraries(ImageGridView PRIVATE Qt6::Gui)
