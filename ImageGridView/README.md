# ImageGridView QML 组件

基于 Qt 6.9 QML 的可复用图片网格组件，支持缩放、拖动、任意行列布局、双视图同步。

- [QML 组件接口](#qml-组件接口)
- [C++ 后端接口](#c-后端接口)
- [QML 使用示例](#qml-使用示例)
- [C++ 使用示例](#c-使用示例)

---

## QML 组件接口

### 属性

| 属性 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `model` | `var` | `null` | 数据模型，需为 `ImageGridModel` 或其子类 |
| `gridColumns` | `int` | `4` | 列数（≤0 时 clamp 为 1） |
| `gridRows` | `int` | `0` | 行数。`0` = 自动计算 `ceil(imageCount / columns)`；`>0` = 使用外部指定值 |
| `spacing` | `real` | `8` | 单元格间距（像素） |
| `cellSize` | `int` | `model.imageSize` 或 `128` | 单元格边长（像素） |
| `scaleFactor` | `real` | `1.0` | 当前缩放因子 |
| `minScale` | `real` | `0.05` | 最小缩放 |
| `maxScale` | `real` | `20.0` | 最大缩放 |
| `baseScale` | `real` | `1.0` | 适配视口的基准缩放（只读） |
| `normalizedX` | `real` | 只读 | 归一化水平位置 `contentX / contentWidth`（0~1），用于双视图同步 |
| `normalizedY` | `real` | 只读 | 归一化垂直位置 `contentY / contentHeight`（0~1） |

### 函数

| 函数 | 签名 | 说明 |
|------|------|------|
| `fitToView()` | 无参 | 计算 `baseScale` 使网格适配当前视口，内容小于视口时居中 |
| `zoomAt(scale, x, y)` | `(real, real, real)` | 以视口坐标 (x, y) 为中心缩放到 scale |
| `setNormalizedX(nx)` | `(real)` | 将内容滚动到归一化水平位置（用于同步） |
| `setNormalizedY(ny)` | `(real)` | 将内容滚动到归一化垂直位置（用于同步） |

### 信号

| 信号 | 说明 |
|------|------|
| `scaleFactorChanged()` | 缩放因子变更 |
| `normalizedXChanged()` | 归一化水平位置变更 |
| `normalizedYChanged()` | 归一化垂直位置变更 |

---

## C++ 后端接口

### IImageSource（`IImageSource.h`）

数据源抽象接口（纯虚类），不依赖 Qt，仅使用标准库类型。

```cpp
class IImageSource {
public:
    virtual ~IImageSource() = default;
    [[nodiscard]] virtual const std::vector<std::string>& sources() const noexcept = 0;
    [[nodiscard]] virtual int nativeImageSize() const noexcept = 0;
    [[nodiscard]] virtual int count() const noexcept = 0;
};
```

| 方法 | 返回 | 说明 |
|------|------|------|
| `sources()` | `const std::vector<std::string>&` | 图片文件的绝对路径列表 |
| `nativeImageSize()` | `int` | 图片的实际像素宽度（用于 QML cellSize 和双视图同步的分辨率补偿） |
| `count()` | `int` | 已加载的图片数量 |

### FolderImageSource（`FolderImageSource.h`）

`IImageSource` 的文件夹实现：扫描指定目录，自动收集 `.png`/`.jpg`/`.jpeg`/`.bmp` 文件，用 `QImageReader` 读取首张图的实际像素尺寸。

```cpp
class FolderImageSource : public IImageSource {
public:
    explicit FolderImageSource(std::filesystem::path folder);
    // 可移动，不可拷贝
    FolderImageSource(FolderImageSource&&) = default;
    FolderImageSource& operator=(FolderImageSource&&) = default;
};
```

### ImageGridModel（`ImageGridModel.h`）

QML 兼容层，通过 `IImageSource` 接口将数据桥接到 `QAbstractListModel`。

#### QML 属性

| 属性 | 类型 | 说明 |
|------|------|------|
| `imageCount` | `int` | 已加载图片数量（只读） |
| `imageSize` | `int` | 单张图片显示像素尺寸（= nativeImageSize，只读） |
| `nativeImageSize` | `int` | 图片实际像素宽度，用于双视图同步的分辨率补偿（只读） |
| `columns` | `int` | 默认列数（可读写，默认 4） |

#### QML 方法

| 方法 | 说明 |
|------|------|
| `loadFolder(path)` | 从指定文件夹加载图片，自动发现，自动检测分辨率 |

#### C++ 方法

| 方法 | 说明 |
|------|------|
| `setSource(unique_ptr<IImageSource>)` | 依赖注入：直接设置任意 `IImageSource` 实现（多态扩展点） |

---

## QML 使用示例

### 基础用法：自动行列

```qml
import ImageGridView

ImageGridView {
    model: modelA
    gridColumns: 4        // 4 列，行数自动 = ceil(imageCount / 4)
}
```

### 指定行列布局

```qml
// 2 行 8 列
ImageGridView {
    model: modelA
    gridColumns: 8
    gridRows: 2
}

// 8 行 2 列
ImageGridView {
    model: modelA
    gridColumns: 2
    gridRows: 8
}
```

### 完整的双视图同步示例

```qml
import QtQuick
import QtQuick.Layouts
import ImageGridView

Window {
    width: 1400; height: 900
    visible: true

    property bool syncLock: false

    RowLayout {
        anchors.fill: parent
        spacing: 4

        ImageGridView {
            id: viewA
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: modelA
            gridColumns: 4
            gridRows: 4          // 4×4 = 16 张图

            onScaleFactorChanged: {
                if (!syncLock) {
                    syncLock = true
                    var ratio = viewA.model.nativeImageSize / viewB.model.nativeImageSize
                    viewB.scaleFactor = viewA.scaleFactor * ratio
                    viewB.setNormalizedX(viewA.normalizedX)
                    viewB.setNormalizedY(viewA.normalizedY)
                    syncLock = false
                }
            }
        }

        ImageGridView {
            id: viewB
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: modelB
            gridColumns: 4
            gridRows: 4
        }
    }

    ImageGridModel {
        id: modelA
        Component.onCompleted: loadFolder(assetsPath + "/low")
    }

    ImageGridModel {
        id: modelB
        Component.onCompleted: loadFolder(assetsPath + "/high")
    }
}
```

---

## C++ 使用示例

### 注入自定义数据源

```cpp
#include "ImageGridModel.h"
#include <memory>

// 自定义数据源
class RemoteImageSource : public IImageSource {
public:
    explicit RemoteImageSource(std::string serverUrl) { /* 从服务器拉取 */ }
    const std::vector<std::string>& sources() const noexcept override { return m_paths; }
    int nativeImageSize() const noexcept override { return 1024; }
    int count() const noexcept override { return m_paths.size(); }
private:
    std::vector<std::string> m_paths;
};

// 注入
auto model = new ImageGridModel;
model->setSource(std::make_unique<RemoteImageSource>("https://img.example.com"));
```

### 在 main.cpp 中注入

```cpp
#include <QQmlApplicationEngine>
#include <QGuiApplication>

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;

    // 通过 setInitialProperties 传递路径
    engine.setInitialProperties({
        {"assetsPath", QCoreApplication::applicationDirPath() + "/assets"}
    });

    engine.loadFromModule("ImageGridView", "Main");
    return app.exec();
}
```

---

## 设计原则

- **数据 / QML 分离**：`IImageSource` 是纯 C++ 抽象接口（仅标准库），`ImageGridModel` 是 QML 兼容层
- **依赖注入**：`ImageGridModel` 持有 `unique_ptr<IImageSource>`，C++ 侧可注入任意多态实现
- **布局与数据分离**：行列数是 QML 渲染层概念，通过 `gridColumns` / `gridRows` 属性外部控制
- **自动分辨率检测**：`FolderImageSource` 读取首张图片的实际像素尺寸作为 `nativeImageSize`
- **双视图同步**：归一化坐标 + 分辨率补偿，对齐 PCBA_v1 的 `adjustedScale` 思路
