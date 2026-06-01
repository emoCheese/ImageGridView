#pragma once

#include <string>
#include <vector>

// 纯 C++ 数据层，使用标准库类型，与 QML 无关
// 负责管理图片路径列表和基本元数据
class ImageDataProvider
{
public:
    explicit ImageDataProvider(std::string group, int imageSize, int count);
    ~ImageDataProvider() = default;

    // 可移动，不可拷贝
    ImageDataProvider(const ImageDataProvider&) = delete;
    ImageDataProvider& operator=(const ImageDataProvider&) = delete;
    ImageDataProvider(ImageDataProvider&&) = default;
    ImageDataProvider& operator=(ImageDataProvider&&) = default;

    [[nodiscard]] const std::vector<std::string>& sources() const noexcept { return m_sources; }
    [[nodiscard]] int imageSize() const noexcept { return m_imageSize; }
    [[nodiscard]] int count() const noexcept { return static_cast<int>(m_sources.size()); }
    [[nodiscard]] int columns() const noexcept { return m_columns; }
    void setColumns(int cols) noexcept { m_columns = cols; }

private:
    std::vector<std::string> m_sources;  // 图片文件绝对路径列表
    int m_imageSize{2410};               // 单张图片逻辑像素尺寸
    int m_columns{4};                    // 网格列数
};
