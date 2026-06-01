import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import ImageGridView

// 应用主窗口，支持单视图和双视图同步两种模式
Window {
    id: mainWindow
    width: 1400
    height: 900
    visible: true
    title: qsTr("图片网格展示")

    // ---- 视图模式 ----
    property bool isSingleView: true
    property bool syncEnabled: true
    property bool syncLock: false   // 防止同步循环触发

    // assets 目录绝对路径，由 main.cpp 通过 setInitialProperties 注入
    property string assetsPath: ""

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // 工具栏
        RowLayout {
            Layout.fillWidth: true
            Layout.margins: 8
            spacing: 12

            Label {
                text: qsTr("模式：")
            }

            Button {
                text: qsTr("单视图")
                checked: mainWindow.isSingleView
                checkable: true
                onClicked: mainWindow.isSingleView = true
            }

            Button {
                text: qsTr("双视图同步")
                checked: !mainWindow.isSingleView
                checkable: true
                onClicked: mainWindow.isSingleView = false
            }

            Item { Layout.fillWidth: true }

            Label {
                text: qsTr("左：%1px  缩放：%2").arg(viewA.model ? viewA.model.nativeImageSize : 0)
                                                  .arg(viewA.scaleFactor.toFixed(2))
            }

            Label {
                visible: !mainWindow.isSingleView
                text: qsTr("右：%1px  缩放：%2").arg(viewB.model ? viewB.model.nativeImageSize : 0)
                                                  .arg(viewB.scaleFactor.toFixed(2))
            }
        }

        // 视图区域
        StackLayout {
            id: stack
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: mainWindow.isSingleView ? 0 : 1

            // 单视图模式
            Item {
                ImageGridView {
                    id: singleViewControl
                    anchors.fill: parent
                    model: modelA
                    gridColumns: 4
                    gridRows: 4
                }
            }

            // 双视图同步模式
            RowLayout {
                spacing: 4

                ImageGridView {
                    id: viewA
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: modelA
                    gridColumns: 8; gridRows: 2

                    onScaleFactorChanged: {
                        if (mainWindow.syncEnabled && !mainWindow.syncLock) {
                            mainWindow.syncLock = true
                            // 分辨率补偿：不同 nativeImageSize 的视图按比例缩放，保持相同视觉等级
                            var ratio = (viewA.model && viewB.model
                                         && viewA.model.nativeImageSize > 0 && viewB.model.nativeImageSize > 0)
                                        ? (viewA.model.nativeImageSize / viewB.model.nativeImageSize) : 1.0
                            // 先缩放（contentWidth 依赖 scaleFactor），再强制同步位置
                            // 即使 onNormalizedX 先于本 handler 用旧 scale 同步了位置，此处覆盖修正
                            viewB.scaleFactor = viewA.scaleFactor * ratio
                            viewB.setNormalizedX(viewA.normalizedX)
                            viewB.setNormalizedY(viewA.normalizedY)
                            mainWindow.syncLock = false
                        }
                    }

                    onNormalizedXChanged: {
                        if (mainWindow.syncEnabled && !mainWindow.syncLock) {
                            mainWindow.syncLock = true
                            viewB.setNormalizedX(viewA.normalizedX)
                            mainWindow.syncLock = false
                        }
                    }

                    onNormalizedYChanged: {
                        if (mainWindow.syncEnabled && !mainWindow.syncLock) {
                            mainWindow.syncLock = true
                            viewB.setNormalizedY(viewA.normalizedY)
                            mainWindow.syncLock = false
                        }
                    }
                }

                ImageGridView {
                    id: viewB
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: modelB
                    gridColumns: 8; gridRows: 2

                    onScaleFactorChanged: {
                        if (mainWindow.syncEnabled && !mainWindow.syncLock) {
                            mainWindow.syncLock = true
                            var ratio = (viewB.model && viewA.model
                                         && viewB.model.nativeImageSize > 0 && viewA.model.nativeImageSize > 0)
                                        ? (viewB.model.nativeImageSize / viewA.model.nativeImageSize) : 1.0
                            viewA.scaleFactor = viewB.scaleFactor * ratio
                            viewA.setNormalizedX(viewB.normalizedX)
                            viewA.setNormalizedY(viewB.normalizedY)
                            mainWindow.syncLock = false
                        }
                    }

                    onNormalizedXChanged: {
                        if (mainWindow.syncEnabled && !mainWindow.syncLock) {
                            mainWindow.syncLock = true
                            viewA.setNormalizedX(viewB.normalizedX)
                            mainWindow.syncLock = false
                        }
                    }

                    onNormalizedYChanged: {
                        if (mainWindow.syncEnabled && !mainWindow.syncLock) {
                            mainWindow.syncLock = true
                            viewA.setNormalizedY(viewB.normalizedY)
                            mainWindow.syncLock = false
                        }
                    }
                }
            }
        }
    }

    // 数据模型
    // loadFolder 扫描指定文件夹内所有图片，自动检测实际分辨率
    // assetsPath 由 main.cpp 注入构建目录下的绝对路径，保证任意工作目录均可用
    ImageGridModel {
        id: modelA
        Component.onCompleted: loadFolder(mainWindow.assetsPath + "/low")
    }

    ImageGridModel {
        id: modelB
        Component.onCompleted: loadFolder(mainWindow.assetsPath + "/high")
    }
}
