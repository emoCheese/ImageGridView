#pragma once

#include <string>
#include <vector>

// 图片数据源抽象接口（纯虚，不依赖 Qt）
// 实现类负责提供图片路径列表和元数据
// ImageGridModel 通过此接口与任意具体数据源解耦
class IImageSource
{
public:
    virtual ~IImageSource() = default;

    // 图片文件绝对路径列表
    [[nodiscard]] virtual const std::vector<std::string>& sources() const noexcept = 0;

    // 图片文件的实际像素宽度（用于 QML cellSize 和双视图同步的分辨率补偿）
    [[nodiscard]] virtual int nativeImageSize() const noexcept = 0;

    // 已加载的图片数量
    [[nodiscard]] virtual int count() const noexcept = 0;
};
