import QtQuick
import QtQuick.Controls

Item {
    id: root

    property var model: null
    property int gridColumns: 4
    property real spacing: 8
    property int cellSize: model ? model.imageSize : 128

    property real scaleFactor: 1.0
    property real minScale: 0.05
    property real maxScale: 20.0
    property real baseScale: 1.0

    property real pinchStartScale: 1.0

    // 同步：归一化位置（0.0 ~ 1.0）
    property real normalizedX: flickable.contentWidth > 0 ? flickable.contentX / flickable.contentWidth : 0
    property real normalizedY: flickable.contentHeight > 0 ? flickable.contentY / flickable.contentHeight : 0

    function setNormalizedX(nx) {
        if (flickable.contentWidth > 0) {
            flickable.contentX = nx * flickable.contentWidth
        }
    }

    function setNormalizedY(ny) {
        if (flickable.contentHeight > 0) {
            flickable.contentY = ny * flickable.contentHeight
        }
    }

    function fitToView() {
        var gw = gridColumns * cellSize + (gridColumns - 1) * spacing
        var rows = Math.ceil((model ? model.imageCount : 0) / gridColumns)
        var gh = rows * cellSize + (rows - 1) * spacing

        if (gw > 0 && gh > 0) {
            baseScale = Math.min(root.width / gw, root.height / gh)
            scaleFactor = baseScale
        }
    }

    function zoomAt(newScale, pivotX, pivotY) {
        var oldScale = root.scaleFactor
        if (oldScale <= 0) {
            return
        }

        // pivot 在 Grid 原始像素坐标系中的位置
        var gridX = (flickable.contentX + pivotX) / oldScale
        var gridY = (flickable.contentY + pivotY) / oldScale

        // 限制缩放范围
        newScale = Math.max(root.minScale, Math.min(root.maxScale, newScale))

        root.scaleFactor = newScale

        // 调整滚动位置，使同一个 grid 像素保持在 pivot 下
        flickable.contentX = gridX * newScale - pivotX
        flickable.contentY = gridY * newScale - pivotY
    }

    onModelChanged: fitToView()
    onWidthChanged: fitToView()
    onHeightChanged: fitToView()
    Component.onCompleted: fitToView()

    Connections {
        target: root.model
        function onModelReset() { Qt.callLater(root.fitToView) }
    }

    Flickable {
        id: flickable
        anchors.fill: parent
        clip: true
        contentWidth: gridContainer.width * root.scaleFactor
        contentHeight: gridContainer.height * root.scaleFactor
        boundsBehavior: Flickable.StopAtBounds

        Item {
            id: gridContainer
            width: root.gridColumns * root.cellSize + (root.gridColumns - 1) * root.spacing
            height: {
                var rows = Math.ceil((root.model ? root.model.imageCount : 0) / root.gridColumns)
                return rows * root.cellSize + (rows - 1) * root.spacing
            }

            Grid {
                id: grid
                columns: root.gridColumns
                spacing: root.spacing

                transform: Scale {
                    origin.x: 0
                    origin.y: 0
                    xScale: root.scaleFactor
                    yScale: root.scaleFactor
                }

                Repeater {
                    model: root.model
                    Image {
                        width: root.cellSize
                        height: root.cellSize
                        source: model.source
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }
            }
        }
    }

    PinchArea {
        anchors.fill: parent

        onPinchStarted: {
            root.pinchStartScale = root.scaleFactor
        }

        onPinchUpdated: {
            var newScale = root.pinchStartScale * pinch.scale
            root.zoomAt(newScale, pinch.center.x, pinch.center.y)
        }
    }

    WheelHandler {
        target: null
        onWheel: event => {
            event.accepted = true
            var factor = event.angleDelta.y > 0 ? 1.15 : 0.87
            var newScale = root.scaleFactor * factor
            root.zoomAt(newScale, event.x, event.y)
        }
    }

    // 边框
    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.color: "#888888"
        border.width: 1
        z: 100
    }

    // 适配按钮
    Button {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 8
        text: qsTr("适配")
        z: 101
        onClicked: root.fitToView()
    }
}
