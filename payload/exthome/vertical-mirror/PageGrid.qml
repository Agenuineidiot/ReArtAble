import QtQuick
import Move.Bezier 1.0
import "GridGeometry.js" as Geometry

Item {
    id: grid
    property var host
    property var pen
    property int divisions: 8
    property var manager: host ? host.tileManager : null
    readonly property var pageId: manager ? manager.pageId : null
    property var lines: []
    property int nextLine: 0
    property bool failed: false
    property bool initialized: false
    signal closed()
    onPageIdChanged: if (initialized) closed()
    onManagerChanged: if (initialized) closed()
    BezierInk { id: ink }
    function rebuild() {
        if (nextLine || !manager || !host.controller) return
        var c=host.controller
        var bounds=manager.sceneBoundingRect
        if (!bounds || !(bounds.width>0 && bounds.height>0)) bounds=c.paperNoteBounds
        if (!bounds || !(bounds.width>0 && bounds.height>0)) bounds=c.paperPortraitBounds
        lines=Geometry.gridLines(bounds,divisions)
        initialized=true
        failed=false
        preview.requestPaint()
    }
    function commit() {
        if (!manager || !pen || !lines.length) return false
        while (nextLine<lines.length) {
            if (!ink.commitWithPen(host.controller,manager,lines[nextLine],pen)) {
                failed=true
                return false
            }
            nextLine++
        }
        return true
    }
    Connections {
        target: grid.manager
        function onTransformChanged() { preview.requestPaint() }
        function onViewportSizeChanged() { preview.requestPaint() }
    }
    Canvas {
        id: preview
        anchors.fill: parent
        onPaint: {
            var ctx=getContext("2d")
            ctx.clearRect(0,0,width,height)
            if (!grid.manager) return
            ctx.beginPath()
            for (var i=grid.nextLine;i<grid.lines.length;i++) {
                var line=grid.lines[i]
                var a=grid.manager.sceneToView(Qt.point(line[0],line[1]))
                var b=grid.manager.sceneToView(Qt.point(line[4],line[5]))
                ctx.moveTo(a.x,a.y)
                ctx.lineTo(b.x,b.y)
            }
            ctx.strokeStyle="white"; ctx.lineWidth=3; ctx.stroke()
            ctx.strokeStyle="#606060"; ctx.lineWidth=1; ctx.stroke()
        }
    }
    Text {
        anchors.centerIn: parent
        visible: grid.initialized && (!grid.lines.length || grid.failed)
        text: grid.failed ? "Grid interrupted. Reopen Drawing tools to retry." : "Grid unavailable at this spacing"
        color: "black"; style: Text.Outline; styleColor: "white"
    }
    MultiPointTouchArea { anchors.fill: parent; mouseEnabled: false }
    MouseArea { anchors.fill: parent }
}
