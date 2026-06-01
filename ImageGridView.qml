import QtQuick
import QtQuick.Controls

// 可复用的图片网格组件，支持缩放、拖动和平移同步
Item {
    id: root

    // ---- 数据与布局 ----
    property var model: null
    property int gridColumns: 4
    property real spacing: 8
    property int cellSize: model ? model.imageSize : 128

    // ---- 缩放 ----
    property real scaleFactor: 1.0
    property real minScale: 0.05
    property real maxScale: 20.0
    property real baseScale: 1.0

    property real pinchStartScale: 1.0

    // ---- 同步：归一化位置（0.0 ~ 1.0），用于双视图联动 ----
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

    // 根据组件尺寸和网格内容计算最佳适配缩放
    function fitToView() {
        var gw = gridColumns * cellSize + (gridColumns - 1) * spacing
        var rows = Math.ceil((model ? model.imageCount : 0) / gridColumns)
        var gh = rows * cellSize + (rows - 1) * spacing

        if (gw > 0 && gh > 0) {
            baseScale = Math.min(root.width / gw, root.height / gh)
            scaleFactor = baseScale
        }
    }

    // 以指定视口坐标 pivot 为中心进行缩放
    function zoomAt(newScale, pivotX, pivotY) {
        var oldScale = root.scaleFactor
        if (oldScale <= 0) {
            return
        }

        // 将 pivot 映射到 Grid 原始像素坐标系（未缩放时）
        var gridX = (flickable.contentX + pivotX) / oldScale
        var gridY = (flickable.contentY + pivotY) / oldScale

        // 限制缩放范围
        newScale = Math.max(root.minScale, Math.min(root.maxScale, newScale))

        root.scaleFactor = newScale

        // 调整滚动位置，使同一个 grid 像素保持在 pivot 下
        var newX = gridX * newScale - pivotX
        var newY = gridY * newScale - pivotY

        // 将内容位置钳制在合法范围内，防止越界导致回弹
        var maxX = Math.max(0, flickable.contentWidth - flickable.width)
        var maxY = Math.max(0, flickable.contentHeight - flickable.height)
        flickable.contentX = Math.max(0, Math.min(newX, maxX))
        flickable.contentY = Math.max(0, Math.min(newY, maxY))
    }

    // 数据或窗口尺寸变化时重新适配
    onModelChanged: fitToView()
    onWidthChanged: fitToView()
    onHeightChanged: fitToView()
    Component.onCompleted: fitToView()

    // 模型重置时延迟适配（等待 QML 绑定更新）
    Connections {
        target: root.model
        function onModelReset() { Qt.callLater(root.fitToView) }
    }

    // 可滚动视口，支持鼠标/触屏拖动平移
    // interactive 保持默认 true，Flickable 仅处理拖动；滚轮由内部 WheelHandler 拦截
    Flickable {
        id: flickable
        anchors.fill: parent
        clip: true
        contentWidth: gridContainer.width * root.scaleFactor
        contentHeight: gridContainer.height * root.scaleFactor
        boundsBehavior: Flickable.StopAtBounds

        // 内容容器：定义网格的总像素尺寸，不受缩放影响
        Item {
            id: gridContainer
            width: root.gridColumns * root.cellSize + (root.gridColumns - 1) * root.spacing
            height: {
                var rows = Math.ceil((root.model ? root.model.imageCount : 0) / root.gridColumns)
                return rows * root.cellSize + (rows - 1) * root.spacing
            }

            // 图片网格，通过 Scale 变换实现缩放
            Grid {
                id: grid
                columns: root.gridColumns
                spacing: root.spacing

                // 从原点 (0,0) 缩放，配合 zoomAt 动态调整内容偏移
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

        // 放在 Flickable 内部，确保在 Flickable 自身处理滚轮事件之前拦截
        // 从而阻止 Flickable 将滚轮事件用于上下滚动，实现「滚轮仅缩放」的交互
        WheelHandler {
            target: null
            onWheel: event => {
                event.accepted = true
                var factor = event.angleDelta.y > 0 ? 1.15 : 0.87
                var newScale = root.scaleFactor * factor
                root.zoomAt(newScale, event.x, event.y)
            }
        }
    }

    // 双指捏合缩放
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

    // 边框
    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.color: "#888888"
        border.width: 2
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
