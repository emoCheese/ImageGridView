#include "ImageGridModel.h"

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
    return m_provider ? m_provider->count() : 0;
}

QVariant ImageGridModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || !m_provider) {
        return {};
    }

    const auto row = index.row();
    if (row < 0 || row >= m_provider->count()) {
        return {};
    }

    // 将 std::string 路径转换为 QUrl，供 QML Image 使用
    if (static_cast<Role>(role) == Role::Source) {
        const auto &sources = m_provider->sources();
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
    return m_provider ? m_provider->count() : 0;
}

int ImageGridModel::imageSize() const noexcept
{
    return m_provider ? m_provider->imageSize() : 0;
}

int ImageGridModel::columns() const noexcept
{
    return m_provider ? m_provider->columns() : 4;
}

void ImageGridModel::setColumns(int columns) noexcept
{
    if (m_provider && m_provider->columns() != columns) {
        m_provider->setColumns(columns);
        emit columnsChanged();
    }
}

void ImageGridModel::loadGroup(const QString &group, int imageSize)
{
    beginResetModel();
    m_provider = std::make_unique<ImageDataProvider>(group.toStdString(), imageSize, 16);
    endResetModel();
    // 重置模型后通知所有绑定属性
    emit imageCountChanged();
    emit imageSizeChanged();
    emit columnsChanged();
}
