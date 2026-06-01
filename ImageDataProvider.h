#pragma once

#include <string>
#include <vector>

class ImageDataProvider
{
public:
    explicit ImageDataProvider(std::string group, int imageSize, int count);
    ~ImageDataProvider() = default;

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
    std::vector<std::string> m_sources;
    int m_imageSize{2410};
    int m_columns{4};
};
