import QtQuick

import QtQuick.Window



Item {

    id: overlay

    clip: true

    property var host: parent ? parent.symmetryHost : null

    property var manager: host ? host.tileManager : null

    property var proxy: null

    property int mode: 0

    property bool editing: false

    property bool menuOpen: false

    property bool placed: false

    property point pivot: Qt.point(0, 0)

    readonly property real defaultAngle: 90

    property real angle: defaultAngle

    property int revision: 0

    readonly property real radians: angle * Math.PI / 180

    function scenePoint(p) {

        return manager.viewToScene(Qt.point(p.x, p.y))

    }

    function screenPoint(p) {

        return manager.sceneToView(Qt.point(p.x, p.y))

    }

    readonly property point centerOnScreen: {

        revision

        return manager ? screenPoint(pivot) : Qt.point(0, 0)

    }

    readonly property real screenAngle: {

        revision

        if (!manager) return angle

        var p = screenPoint(Qt.point(pivot.x + 200 * Math.cos(radians),

                                     pivot.y + 200 * Math.sin(radians)))

        return Math.atan2(p.y - centerOnScreen.y, p.x - centerOnScreen.x) * 180 / Math.PI

    }

    Connections {

        target: overlay.manager

        function onTransformChanged() { overlay.revision++ }

        function onViewportSizeChanged() { overlay.revision++ }

    }

    Component {

        id: stateComponent

        QtObject {

            objectName: "RmSymmetryAxisState"

            property int mirrorMode: overlay.mode

            property real mirrorX: overlay.pivot.x

            property real mirrorY: overlay.pivot.y

            property real mirrorAngle: overlay.angle

        }

    }

    function attachState() {

        if (proxy) { proxy.destroy(); proxy = null }

        if (manager) {

            proxy = stateComponent.createObject(manager)

            if (proxy) console.info("symmetry overlay attached")

        }

        mode = 0

        editing = false

        placed = false

    }

    onManagerChanged: Qt.callLater(attachState)

    Component.onDestruction: if (proxy) proxy.destroy()

    function recenter() {

        if (!manager) return false

        var controller = host.controller

        var bounds = controller ? controller.paperNoteBounds : null

        if (controller && (!bounds || !(bounds.width > 0 && bounds.height > 0)))

            bounds = controller.paperPortraitBounds

        if (!bounds || !(bounds.width > 0 && bounds.height > 0))

            bounds = manager.sceneBoundingRect

        if (!bounds || !(bounds.width > 0 && bounds.height > 0)) return false

        pivot = Qt.point(bounds.x + bounds.width / 2, bounds.y + bounds.height / 2)

        placed = true

        return true

    }

    function selectMode(value) {

        if (!manager || !proxy) return

        if (!placed && value && !recenter()) return

        mode = value

        editing = false

        menuOpen = false

    }

    readonly property int axisCount: mode === 4 ? 2 : (mode === 2 ? 1 : 0)

    readonly property color guideColor: "#808080"

    readonly property int dotRadius: 3

    // While adjusting, repaint the preview as one image on each geometry change.

    Loader {

        anchors.fill: parent

        active: overlay.editing && overlay.axisCount > 0

        sourceComponent: Canvas {

            property point center: overlay.centerOnScreen

            property real angleDegrees: overlay.screenAngle

            property int axes: overlay.axisCount

            onCenterChanged: requestPaint()

            onAngleDegreesChanged: requestPaint()

            onAxesChanged: requestPaint()

            onAvailableChanged: if (available) requestPaint()

            onPaint: {

                var ctx = getContext("2d")

                ctx.clearRect(0, 0, width, height)

                ctx.fillStyle = overlay.guideColor.toString()

                var steps = Math.ceil(Math.hypot(width, height) / 36)

                for (var axis = 0; axis < axes; ++axis) {

                    var direction = (angleDegrees + axis * 90) * Math.PI / 180

                    var dx = Math.cos(direction), dy = Math.sin(direction)

                    var mid = (width / 2 - center.x) * dx + (height / 2 - center.y) * dy

                    for (var i = -steps; i <= steps; ++i) {

                        var along = mid + i * 18

                        var x = center.x + along * dx, y = center.y + along * dy

                        ctx.beginPath()

                        ctx.arc(x, y, overlay.dotRadius, 0, 2 * Math.PI)

                        ctx.fill()

                    }

                }

            }

        }

    }

    Repeater {

        model: overlay.editing ? 0 : overlay.axisCount

        delegate: Item {

            id: guide

            enabled: false

            readonly property real direction: (overlay.screenAngle + index * 90) * Math.PI / 180

            readonly property real dx: Math.cos(direction)

            readonly property real dy: Math.sin(direction)

            readonly property real mid: (overlay.width/2-overlay.centerOnScreen.x)*dx

                                       + (overlay.height/2-overlay.centerOnScreen.y)*dy

            readonly property int steps: Math.ceil(Math.hypot(overlay.width,overlay.height)/36)

            Repeater {

                model: guide.steps*2 + 1

                delegate: Rectangle {

                    readonly property real along: (index-guide.steps)*18 + guide.mid

                    x: Math.round(overlay.centerOnScreen.x + along*guide.dx)-overlay.dotRadius

                    y: Math.round(overlay.centerOnScreen.y + along*guide.dy)-overlay.dotRadius

                    visible: x >= 0 && y >= 0 && x+width <= overlay.width && y+height <= overlay.height

                    width: overlay.dotRadius*2; height: width; radius: overlay.dotRadius

                    color: overlay.guideColor

                }

            }

        }

    }

    Repeater {

        model: overlay.editing && overlay.mode ? 2 : 0

        delegate: Rectangle {

            id: handle

            readonly property real radiusFromCenter: index === 0 ? 0 : 85

            x: overlay.centerOnScreen.x + radiusFromCenter * Math.cos(overlay.screenAngle * Math.PI / 180) - width / 2

            y: overlay.centerOnScreen.y + radiusFromCenter * Math.sin(overlay.screenAngle * Math.PI / 180) - height / 2

            width: 38; height: 38; radius: 19

            color: "white"; border.color: "black"; border.width: 2

            Text { anchors.centerIn: parent; text: index === 0 ? "✥" : "↻"; font.pixelSize: 23; color: "black" }

            MouseArea {

                anchors.fill: parent

                preventStealing: true

                property point offset

                onPressed: function(mouse) {

                    var p = mapToItem(overlay, mouse.x, mouse.y)

                    offset = Qt.point(overlay.centerOnScreen.x-p.x, overlay.centerOnScreen.y-p.y)

                }

                id: axisDrag
                property point pendingPosition
                Timer {
                    id: axisFrame
                    interval: 32
                    onTriggered: axisDrag.applyPosition(axisDrag.pendingPosition)
                }
                onPositionChanged: function(mouse) {
                    if (!pressed) return
                    pendingPosition=mapToItem(overlay, mouse.x, mouse.y)
                    if (!axisFrame.running) axisFrame.start()
                }
                onReleased: {
                    if (axisFrame.running) {
                        axisFrame.stop()
                        applyPosition(pendingPosition)
                    }
                }
                onCanceled: axisFrame.stop()
                function applyPosition(p) {
                    if (!overlay.editing || !overlay.manager) return
                    if (index === 0) overlay.pivot = overlay.scenePoint(Qt.point(p.x + offset.x, p.y + offset.y))

                    else {

                        var s = overlay.scenePoint(p)

                        var degrees = Math.atan2(s.y - overlay.pivot.y, s.x - overlay.pivot.x) * 180 / Math.PI

                        overlay.angle = Math.round(degrees / 5) * 5

                    }

                }

            }

        }

    }

    Loader {

        id: bezier

        anchors.fill: parent

        source: "BezierEditor.qml"

        onLoaded: {

            item.host = Qt.binding(function() { return overlay.host })

            item.fillPercent = Qt.binding(function() { return overlay.shapeFillPercent })
            item.paletteProfile = Qt.binding(function() { return overlay.shapeFillProfile })
            item.pen = Qt.binding(function() { return overlay.parent.bezierPen })

        }

    }

    Loader {

        id: lazy

        anchors.fill: parent

        source: "LazyPen.qml"

        onLoaded: {

            item.host = Qt.binding(function() { return overlay.host })



        }

    }

    objectName: "moveDrawingToolsController"
    Loader {
        id: lasso
        anchors.fill: parent
        active: false
        source: "LassoFill.qml"
        onActiveChanged: if (!active && overlay.lassoLazyShort && lazy.item && lazy.item.lag === 1) lazy.item.selectMode(0)
        onLoaded: {
            if (overlay.lassoLazyShort && lazy.item) lazy.item.selectMode(1)
            item.fillPercent=overlay.lassoPercent
            item.paletteProfile=overlay.lassoProfile
            item.host=Qt.binding(function(){return overlay.host})
            item.pen=Qt.binding(function(){return overlay.parent.bezierPen})
        }
    }
    Connections {
        target: lasso.item
        function onFinished() { lasso.active=false }
    }
    readonly property bool gridActive: gridLoader.active
    property int gridDivisions: 8
    readonly property bool gridLocked: !!gridLoader.item && gridLoader.item.nextLine>0
    readonly property bool gridReady: !!gridLoader.item && gridLoader.item.lines.length>0
    readonly property bool gridFailed: !!gridLoader.item && gridLoader.item.failed
    Loader {
        id: gridLoader
        anchors.fill: parent
        active: false
        source: "PageGrid.qml"
        onLoaded: {
            item.host=overlay.host
            item.pen=Qt.binding(function(){ return overlay.parent.bezierPen })
            item.divisions=overlay.gridDivisions
            item.rebuild()
        }
    }
    Connections {
        target: gridLoader.item
        function onClosed() { gridLoader.active=false }
    }
    function gridChoice(action) {
        if (action==="Grid") {
            if (curveActive || editing || lazyMode || lassoActive) return false
            gridLoader.active=true
        } else if (action==="Cancel") gridLoader.active=false
        else if (!gridLoader.item) return false
        else if (action==="Done" || action==="Retry") {
            if (!gridLoader.item.commit()) return false
            gridLoader.active=false
        } else {
            if (gridLocked) return false
            gridDivisions=Math.max(2,Math.min(32,gridDivisions+(action==="Closer" ? 1 : -1)))
            gridLoader.item.divisions=gridDivisions
            gridLoader.item.rebuild()
        }
        return true
    }
    onVisibleChanged: if (!visible) { lasso.active=false; gridLoader.active=false }
    readonly property bool lassoActive: lasso.active
    property bool lassoLazyShort: false
    property int shapeFillPercent: 0
    property var shapeFillProfile
    property int lassoPercent: 100
    property var lassoProfile
    function toggleLasso(percent, profile) {
        if (!lasso.active && (curveActive || editing || lazyMode || (lassoLazyShort && !lazy.item))) return false
        if (!lasso.active) { lassoPercent=percent; lassoProfile=profile }
        lasso.active=!lasso.active
        return true
    }
    readonly property int lazyMode: lazy.item ? lazy.item.lag : 0
    readonly property bool curveActive: !!bezier.item && bezier.item.drawing
    readonly property bool shapeActive: curveActive && !!bezier.item.shape

    readonly property bool curveReady: curveActive && bezier.item.nodes.length >= 2
    readonly property bool curveFailed: curveActive && bezier.item.failed
    function applyChoice(group, action) {
        if (curveActive) {
            if (group !== (shapeActive ? "Shapes" : "Bézier")) return false

            if (action === "Cancel") bezier.item.cancel()
            else if (curveReady && (action === "Done" || action === "Retry")) bezier.item.finish()
            return !curveActive
        }
        if (editing) {
            if (group !== "Symmetry") return false
            if (action === "Done adjusting") editing=false
            else if (action === "Recenter") recenter()
            else if (action === "Reset rotation") angle=defaultAngle
            else return false
            return true
        }
        if (group === "Lazy Pen" && lazy.item) {
            var strength=["Off","Short","Long","Medium"].indexOf(action)
            if (strength < 0) return false
            lazy.item.selectMode(strength)
            return !lazy.item.failed
        }
        if (group === "Symmetry") {
            if (action === "Off") selectMode(0)
            else if (action === "Mirror") selectMode(2)
            else if (action === "Quad") selectMode(4)
            else if (!mode) return false
            else if (action === "Adjust axis") editing=true
            else if (action === "Recenter") recenter()
            else if (action === "Reset rotation") angle=defaultAngle
            else return false
            return true
        }
        if ((group === "Shapes" || group === "Polygons") && bezier.item && !lazyMode) {

            bezier.item.startShape(action)

            return true

        }

        if (group === "Bézier" && action === "Start curve" && bezier.item && !lazyMode) {

            bezier.item.start()
            return true
        }
        return false
    }
}
