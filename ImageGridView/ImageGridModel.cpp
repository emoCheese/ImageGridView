#include "ImageGridModel.h"

#include "FolderImageSource.h"

#include <QString>
#include <QUrl>

ImageGridModel::ImageGridModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

int ImageGridModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid()) {
        return 0;   // 扁平列表，无层级
    }
    return m_source ? m_source->count() : 0;
}

QVariant ImageGridModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || !m_source) {
        return {};
    }

    const auto row = index.row();
    if (row < 0 || row >= m_source->count()) {
        return {};
    }

    // 将 std::string 路径转换为 QUrl，供 QML Image 使用
    if (static_cast<Role>(role) == Role::Source) {
        const auto &sources = m_source->sources();
        return QUrl::fromLocalFile(QString::fromStdString(sources[static_cast<std::size_t>(row)]));
    }

    return {};
}

QHash<int, QByteArray> ImageGridModel::roleNames() const
{
    return {
        {static_cast<int>(Role::Source), QByteArrayLiteral("source")}
    };
}

int ImageGridModel::imageCount() const noexcept
{
    return m_source ? m_source->count() : 0;
}

int ImageGridModel::imageSize() const noexcept
{
    // 显示尺寸与原始分辨率一致
    return m_source ? m_source->nativeImageSize() : 0;
}

int ImageGridModel::nativeImageSize() const noexcept
{
    // 用于双视图同步的分辨率补偿：不同分辨率视图间的 scaleFactor 需按比例调整
    return m_source ? m_source->nativeImageSize() : 0;
}

int ImageGridModel::columns() const noexcept
{
    return m_columns;
}

void ImageGridModel::setColumns(int columns) noexcept
{
    if (columns < 1) {
        columns = 1;   // 容错：列数至少为 1
    }
    if (m_columns != columns) {
        m_columns = columns;
        emit columnsChanged();
    }
}

void ImageGridModel::loadFolder(const QString &folderPath)
{
    auto source = std::make_unique<FolderImageSource>(
        std::filesystem::path(folderPath.toStdString()));
    setSource(std::move(source));
}

void ImageGridModel::setSource(std::unique_ptr<IImageSource> source)
{
    beginResetModel();
    m_source = std::move(source);
    endResetModel();

    emit imageCountChanged();
    emit imageSizeChanged();
    emit nativeImageSizeChanged();
    emit columnsChanged();
}

void ImageGridModel::refreshFromSource()
{
    if (!m_source) {
        return;
    }
    // 触发模型刷新（当前数据源不支持动态更新，预留接口）
    const auto idx = index(0);
    emit dataChanged(idx, idx);   // no-op if rowCount=0
}
