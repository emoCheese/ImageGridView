# ImageGridView

基于 Qt 6.9 + QML 的图片网格展示组件，支持缩放、拖动、双视图同步。

## 目录结构

```
ImageGridView/
├── CMakeLists.txt              # 顶层 CMake（demo 应用）
├── main.cpp                    # demo 入口
├── Main.qml                    # demo UI
├── README.md                   # 顶层 README（本文件）
├── assets/                     # 测试图片
│   ├── low/                    # 低分辨率（512px）
│   └── high/                   # 高分辨率（2140px）
└── ImageGridView/              # QML 组件库（可作为子项目引入）
    ├── CMakeLists.txt          # 库 CMake
    ├── README.md               # 库接口文档
    ├── ImageGridView.qml       # 可复用网格组件
    ├── IImageSource.h          # 数据源抽象接口
    ├── FolderImageSource.h/cpp # 文件夹数据源实现
    └── ImageGridModel.h/cpp    # QML 兼容层（QAbstractListModel）
```

## 构建

```bash
# 配置
cmake -B build/Desktop_Qt_6_9_3_GCC-Debug \
  -DCMAKE_PREFIX_PATH=/home/fox2/Qt/6.9.3/gcc_64 \
  -DCMAKE_GENERATOR=Ninja \
  -DCMAKE_BUILD_TYPE=Debug \
  -DCMAKE_CXX_FLAGS_INIT=-DQT_QML_DEBUG

# 编译
cmake --build build/Desktop_Qt_6_9_3_GCC-Debug
```

二进制输出：`build/Desktop_Qt_6_9_3_GCC-Debug/appImageGridView`

## 在其他 C++ 项目中引用

### add_subdirectory 方式

```cmake
# 顶层 CMakeLists.txt
add_subdirectory(path/to/ImageGridView)
target_link_libraries(MyApp PRIVATE ImageGridView)
```

```qml
// 在 QML 中
import ImageGridView

ImageGridView {
    model: myModel
    gridColumns: 4
}
```

### 定义新数据源（C++ 侧）

```cpp
#include "IImageSource.h"

class MyCustomSource : public IImageSource {
public:
    const std::vector<std::string>& sources() const noexcept override { return m_paths; }
    int nativeImageSize() const noexcept override { return 512; }
    int count() const noexcept override { return m_paths.size(); }
private:
    std::vector<std::string> m_paths;
};

// 注入到 model
model->setSource(std::make_unique<MyCustomSource>());
```

## 交互行为

- **滚轮**：以鼠标为中心缩放，不移动图像
- **鼠标拖动 / 触屏拖动**：平移图像
- **双指捏合**：以捏合中心为 pivot 缩放
- **适配按钮**：自动缩放使网格填满视口

## 文档

详细组件 API 见 `ImageGridView/README.md`。
