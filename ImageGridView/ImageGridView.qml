import QtQuick
import QtQuick.Controls

// 可复用的图片网格组件，支持缩放、拖动和平移同步
Item {
    id: root

    // ---- 数据与布局 ----
    property var model: null
    property int gridColumns: 4                            // 列数（clamp ≥ 1）
    property int gridRows: 0                               // 行数（0 = 自动计算 = ceil(count / columns)）
    property real spacing: 8
    property int cellSize: model ? model.imageSize : 128

    // 容错：返回有效的列数（≤0 时退化为 1 列）
    function effectiveColumns() {
        return Math.max(1, gridColumns)
    }

    // 容错：返回有效的行数
    //   gridRows > 0 → 使用外部指定值
    //   gridRows ≤ 0 → 自动 = ceil(imageCount / columns)
    function effectiveRows() {
        if (gridRows > 0) return gridRows
        return Math.max(1, Math.ceil((model ? model.imageCount : 0) / effectiveColumns()))
    }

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

    // 计算 baseScale 使网格刚好适配当前视口（宽或高中较大的一方填满）
    // 缩放后若内容小于视口，居中显示（允许 contentX/Y 为负值实现居中偏移）
    function fitToView() {
        var cols = effectiveColumns()
        var rows = effectiveRows()
        var gw = cols * cellSize + (cols - 1) * spacing
        var gh = rows * cellSize + (rows - 1) * spacing

        if (gw > 0 && gh > 0) {
            baseScale = Math.min(root.width / gw, root.height / gh)
            scaleFactor = baseScale
        }

        // 适配后若内容小于视口，居中显示
        // Math.min(0, ...) / 2：当内容 < 视口时得负值（向左上偏移），否则为 0（靠边）
        flickable.contentX = Math.min(0, (flickable.contentWidth - root.width) / 2)
        flickable.contentY = Math.min(0, (flickable.contentHeight - root.height) / 2)
    }

    // 以指定视口坐标 pivot 为中心进行缩放，pivot 固定在屏幕上不移动
    //
    // 算法：
    //   1. 计算 pivot 在 Grid 原始（未缩放）像素坐标中的位置
    //        gridPos = (contentPos + pivot) / oldScale
    //      其中 contentPos 是 Flickable 视口左上角的内容偏移，
    //      pivot 是鼠标在视口内的位置，oldScale 是当前缩放比。
    //      结果：当前缩放状态下，鼠标正下方是网格的哪个像素。
    //
    //   2. 施加新缩放 newScale
    //
    //   3. 保持同一个 grid 像素仍位于 pivot 正下方，反算 contentPos：
    //        newContentPos = gridPos * newScale - pivot
    //
    //   4. 钳位到合法范围：
    //      ┌─ 内容 ≥ 视口 → contentPos ∈ [0, contentSize - viewportSize]  （正常滚动）
    //      └─ 内容 < 视口 → contentPos ∈ [contentSize - viewportSize, 0]（允许负值居中，
    //         避免缩小后内容被锁死在左上角，导致缩放不以鼠标为中心）
    function zoomAt(newScale, pivotX, pivotY) {
        var oldScale = root.scaleFactor
        if (oldScale <= 0) {
            return
        }

        // 步骤 1：pivot → Grid 原始坐标系（除以当前缩放，还原到未缩放尺寸）
        var gridX = (flickable.contentX + pivotX) / oldScale
        var gridY = (flickable.contentY + pivotY) / oldScale

        // 步骤 2：限制缩放范围到 [minScale, maxScale]
        newScale = Math.max(root.minScale, Math.min(root.maxScale, newScale))

        // 应用缩放（contentWidth / contentHeight 的绑定随之重算）
        root.scaleFactor = newScale

        // 步骤 3：保持 pivot 不动，反算新 contentPosition
        var newX = gridX * newScale - pivotX
        var newY = gridY * newScale - pivotY

        // 步骤 4：钳位
        //   min: 内容 ≤ 视口时为负值（允许居中偏移），内容 ≥ 视口时为 0
        var minX = Math.min(0, flickable.contentWidth - flickable.width)
        var minY = Math.min(0, flickable.contentHeight - flickable.height)
        //   max: 内容 ≥ 视口时为 contentSize - viewportSize，内容 ≤ 视口时为 0
        var maxX = Math.max(0, flickable.contentWidth - flickable.width)
        var maxY = Math.max(0, flickable.contentHeight - flickable.height)

        flickable.contentX = Math.max(minX, Math.min(newX, maxX))
        flickable.contentY = Math.max(minY, Math.min(newY, maxY))
    }

    // 数据或窗口尺寸/行列变动时重新适配
    onModelChanged: fitToView()
    onWidthChanged: fitToView()
    onHeightChanged: fitToView()
    onGridColumnsChanged: fitToView()
    onGridRowsChanged: fitToView()
    Component.onCompleted: fitToView()

    // 模型重置时延迟适配（等待 QML 绑定更新）
    Connections {
        target: root.model
        function onModelReset() { Qt.callLater(root.fitToView) }
    }

    // 可滚动视口容器
    // interactive: false — Flickable 不处理任何输入事件，仅作滚动容器
    // 所有交互（拖动、滚轮、捏合）由 root 层的 PointerHandler 接管（viewport 坐标）
    Flickable {
        id: flickable
        anchors.fill: parent
        clip: true
        interactive: false
        contentWidth: gridContainer.width * root.scaleFactor
        contentHeight: gridContainer.height * root.scaleFactor
        boundsBehavior: Flickable.StopAtBounds

        // 内容容器：定义网格的总像素尺寸，不受缩放影响
        Item {
            id: gridContainer
            width: root.effectiveColumns() * root.cellSize + (root.effectiveColumns() - 1) * root.spacing
            height: root.effectiveRows() * root.cellSize + (root.effectiveRows() - 1) * root.spacing

            // 图片网格，通过 Scale 变换实现缩放
            // rows: gridRows > 0 时显式指定行数以限制布局，否则自动流动
            Grid {
                id: grid
                columns: root.effectiveColumns()
                rows: root.gridRows > 0 ? root.gridRows : undefined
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
    }

    // 滚轮缩放
    // 在 root 层处理（viewport 坐标），Flickable.interactive=false 确保不重复处理
    WheelHandler {
        target: null
        onWheel: event => {
            event.accepted = true
            var factor = event.angleDelta.y > 0 ? 1.15 : 0.87
            var newScale = root.scaleFactor * factor
            root.zoomAt(newScale, event.x, event.y)
        }
    }

    // 鼠标/触屏拖动平移
    // contentX = initialX - translation.x 复刻 Flickable 内置滚动行为：
    //   translation.x > 0（向右拖）→ contentX 减小 → 内容相对视口右移（看到左侧内容）
    // 钳位范围与 zoomAt 一致：
    //   内容 ≥ 视口 → [0, contentSize - viewportSize] 正常滚动
    //   内容 < 视口 → [负值, 0]                 允许拖动居中显示
    DragHandler {
        id: dragHandler
        target: null
        property real initialX: 0
        property real initialY: 0

        onActiveChanged: {
            if (active) {
                initialX = flickable.contentX
                initialY = flickable.contentY
            }
        }

        onTranslationChanged: {
            if (active) {
                var newX = initialX - translation.x
                var newY = initialY - translation.y
                // 与 zoomAt 一致的钳位：内容小于视口时允许负值，实现居中偏移
                var minX = Math.min(0, flickable.contentWidth - flickable.width)
                var minY = Math.min(0, flickable.contentHeight - flickable.height)
                var maxX = Math.max(0, flickable.contentWidth - flickable.width)
                var maxY = Math.max(0, flickable.contentHeight - flickable.height)
                flickable.contentX = Math.max(minX, Math.min(newX, maxX))
                flickable.contentY = Math.max(minY, Math.min(newY, maxY))
            }
        }
    }

    // 双指捏合缩放
    // PinchHandler 与 DragHandler 可共存，Qt 自动区分单指/多指手势
    PinchHandler {
        id: pinchHandler
        target: null

        onActiveChanged: {
            if (active) {
                root.pinchStartScale = root.scaleFactor
            }
        }

        onScaleChanged: {
            if (active) {
                var newScale = root.pinchStartScale * scale
                root.zoomAt(newScale, centroid.position.x, centroid.position.y)
            }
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
