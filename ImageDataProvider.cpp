#include "ImageDataProvider.h"

#include <filesystem>

ImageDataProvider::ImageDataProvider(std::string group, int imageSize, int count)
    : m_imageSize(imageSize)
{
    namespace fs = std::filesystem;

    auto assetsDir = fs::current_path() / "assets";
    if (!fs::exists(assetsDir)) {
        assetsDir = fs::path("/home/fox2/qt_project/ImageGridView/assets");
    }

    m_sources.reserve(static_cast<std::size_t>(count));
    for (int i = 0; i < count; ++i) {
        auto path = assetsDir / (group + "_" + std::to_string(i) + ".png");
        if (fs::exists(path)) {
            m_sources.emplace_back(fs::absolute(path).string());
        }
    }
}
