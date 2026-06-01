#pragma once

#include <QAbstractListModel>
#include <QtQml/qqml.h>
#include <memory>

#include "ImageDataProvider.h"

// QML 兼容层：将 ImageDataProvider 的纯 C++ 数据桥接到 QAbstractListModel
// 负责 QString / QVariant / QUrl 类型转换，向 QML 暴露数据为 model role
class ImageGridModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int imageCount READ imageCount NOTIFY imageCountChanged FINAL)
    Q_PROPERTY(int imageSize READ imageSize NOTIFY imageSizeChanged FINAL)
    Q_PROPERTY(int columns READ columns WRITE setColumns NOTIFY columnsChanged FINAL)

public:
    // 向 QML 暴露的 role：每张图片的 file:// URL
    enum class Role : int {
        Source = Qt::UserRole + 1
    };
    Q_ENUM(Role)

    explicit ImageGridModel(QObject *parent = nullptr);
    ~ImageGridModel() override = default;

    // Rule of Zero：不可拷贝/移动（QObject 语义）
    ImageGridModel(const ImageGridModel&) = delete;
    ImageGridModel& operator=(const ImageGridModel&) = delete;
    ImageGridModel(ImageGridModel&&) = delete;
    ImageGridModel& operator=(ImageGridModel&&) = delete;

    [[nodiscard]] int rowCount(const QModelIndex &parent = QModelIndex{}) const override;
    [[nodiscard]] QVariant data(const QModelIndex &index, int role) const override;
    [[nodiscard]] QHash<int, QByteArray> roleNames() const override;

    [[nodiscard]] int imageCount() const noexcept;
    [[nodiscard]] int imageSize() const noexcept;
    [[nodiscard]] int columns() const noexcept;

    void setColumns(int columns) noexcept;

    // 从 assets 目录加载一组图片，group 为文件名前缀，imageSize 为逻辑像素尺寸
    Q_INVOKABLE void loadGroup(const QString &group, int imageSize);

signals:
    void columnsChanged();
    void imageCountChanged();
    void imageSizeChanged();

private:
    std::unique_ptr<ImageDataProvider> m_provider;
};
