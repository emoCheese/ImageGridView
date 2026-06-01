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
                text: qsTr("左：%1x%2  缩放：%3").arg(viewA.model ? viewA.model.imageSize : 0)
                                                  .arg(viewA.model ? viewA.model.imageSize : 0)
                                                  .arg(viewA.scaleFactor.toFixed(2))
            }

            Label {
                visible: !mainWindow.isSingleView
                text: qsTr("右：%1x%2  缩放：%3").arg(viewB.model ? viewB.model.imageSize : 0)
                                                  .arg(viewB.model ? viewB.model.imageSize : 0)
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

                    onScaleFactorChanged: {
                        if (mainWindow.syncEnabled && !mainWindow.syncLock) {
                            mainWindow.syncLock = true
                            viewB.scaleFactor = viewA.scaleFactor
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

                    onScaleFactorChanged: {
                        if (mainWindow.syncEnabled && !mainWindow.syncLock) {
                            mainWindow.syncLock = true
                            viewA.scaleFactor = viewB.scaleFactor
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
    ImageGridModel {
        id: modelA
        Component.onCompleted: loadGroup("low", 512)
    }

    ImageGridModel {
        id: modelB
        Component.onCompleted: loadGroup("high", 2140)
    }


}
