#include "FolderImageSource.h"

#include <QImageReader>
#include <algorithm>

namespace fs = std::filesystem;

FolderImageSource::FolderImageSource(fs::path folder)
{
    if (!fs::exists(folder) || !fs::is_directory(folder)) {
        return;
    }

    // 收集所有支持的图片格式
    for (const auto &entry : fs::directory_iterator(folder)) {
        if (!entry.is_regular_file()) {
            continue;
        }
        const auto &ext = entry.path().extension().string();
        if (ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".bmp") {
            m_sources.emplace_back(fs::absolute(entry.path()).string());
        }
    }

    // 按文件名排序，保证视图排列可预测
    std::sort(m_sources.begin(), m_sources.end());

    // 读取首张图片的实际像素尺寸
    if (!m_sources.empty()) {
        QImageReader reader(QString::fromStdString(m_sources.front()));
        reader.setAutoTransform(true);
        const auto size = reader.size();
        m_nativeImageSize = std::max(size.width(), size.height());
    }
}
