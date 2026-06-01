#pragma once

#include <QAbstractListModel>
#include <QtQml/qqml.h>
#include <memory>

#include "ImageDataProvider.h"

class ImageGridModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int imageCount READ imageCount NOTIFY imageCountChanged FINAL)
    Q_PROPERTY(int imageSize READ imageSize NOTIFY imageSizeChanged FINAL)
    Q_PROPERTY(int columns READ columns WRITE setColumns NOTIFY columnsChanged FINAL)

public:
    enum class Role : int {
        Source = Qt::UserRole + 1
    };
    Q_ENUM(Role)

    explicit ImageGridModel(QObject *parent = nullptr);
    ~ImageGridModel() override = default;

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

    Q_INVOKABLE void loadGroup(const QString &group, int imageSize);

signals:
    void columnsChanged();
    void imageCountChanged();
    void imageSizeChanged();

private:
    std::unique_ptr<ImageDataProvider> m_provider;
};
