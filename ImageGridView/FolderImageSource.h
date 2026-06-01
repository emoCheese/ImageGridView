#pragma once

#include "IImageSource.h"

#include <filesystem>
#include <string>
#include <vector>

// 文件夹数据源：扫描指定文件夹，自动收集所有图片文件
// 读取首张图片的实际像素尺寸作为 nativeImageSize
// 文件按名称排序以保证视图可预测
class FolderImageSource : public IImageSource
{
public:
    // folder: 包含图片的文件夹路径
    // 自动收集 *.png / *.jpg / *.jpeg / *.bmp 文件
    explicit FolderImageSource(std::filesystem::path folder);

    ~FolderImageSource() override = default;

    // 可移动，不可拷贝
    FolderImageSource(const FolderImageSource&) = delete;
    FolderImageSource& operator=(const FolderImageSource&) = delete;
    FolderImageSource(FolderImageSource&&) = default;
    FolderImageSource& operator=(FolderImageSource&&) = default;

    [[nodiscard]] const std::vector<std::string>& sources() const noexcept override { return m_sources; }
    [[nodiscard]] int nativeImageSize() const noexcept override { return m_nativeImageSize; }
    [[nodiscard]] int count() const noexcept override { return static_cast<int>(m_sources.size()); }

private:
    std::vector<std::string> m_sources;
    int m_nativeImageSize{0};
};
