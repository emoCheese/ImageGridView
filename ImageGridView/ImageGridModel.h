#pragma once

#include <QAbstractListModel>
#include <QtQml/qqml.h>
#include <memory>

#include "IImageSource.h"

// QML 兼容层：通过 IImageSource 接口将外部数据源桥接到 QAbstractListModel
// 负责 QString / QVariant / QUrl 类型转换，向 QML 暴露数据为 model role
//
// 数据源通过依赖注入方式设置：
//   1. QML 中调用 loadFolder(path) → 创建 FolderImageSource
//   2. C++ 中调用 setSource(unique_ptr<IImageSource>) → 注入任意实现（多态）
class ImageGridModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int imageCount READ imageCount NOTIFY imageCountChanged FINAL)
    Q_PROPERTY(int imageSize READ imageSize NOTIFY imageSizeChanged FINAL)
    Q_PROPERTY(int nativeImageSize READ nativeImageSize NOTIFY nativeImageSizeChanged FINAL)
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
    [[nodiscard]] int nativeImageSize() const noexcept;
    [[nodiscard]] int columns() const noexcept;

    void setColumns(int columns) noexcept;

    // 从文件夹路径加载图片（自动发现，自动检测分辨率）
    Q_INVOKABLE void loadFolder(const QString &folderPath);

    // 依赖注入：直接设置任意 IImageSource 实现（多态扩展点）
    void setSource(std::unique_ptr<IImageSource> source);

signals:
    void columnsChanged();
    void imageCountChanged();
    void imageSizeChanged();
    void nativeImageSizeChanged();

private:
    void refreshFromSource();

    std::unique_ptr<IImageSource> m_source;
    int m_columns{4};   // 默认列数，由 QML 的 gridColumns 属性可覆盖
};
