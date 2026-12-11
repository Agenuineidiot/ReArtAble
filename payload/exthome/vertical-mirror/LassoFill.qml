import QtQuick
import com.remarkable
import Move.Bezier 1.0
import xofm.libs.toolbar
import "LassoGeometry.js" as Geometry

Item {
    id: editor
    property var host
    property var pen
    property int fillPercent: 100
    property var paletteProfile
    property real smoothingReach: 0
    function boundary() { return Geometry.smoothBoundary(points,smoothingReach) }
    readonly property var manager: host ? host.tileManager : null
    readonly property var pageId: manager ? manager.pageId : null
    property var points: []
    property string message: ""
    signal finished()
    onPageIdChanged: if (points.length) finished()
    BezierInk { id: ink }
    FillPen { id: fill; pen: editor.pen; fillPercent: editor.fillPercent; paletteProfile: editor.paletteProfile }
    Canvas {
        id: preview
        anchors.fill: parent
        onPaint: {
            var c=getContext("2d")
            c.clearRect(0,0,width,height)
            if (!editor.manager || !editor.points.length) return
            c.beginPath()
            var outline=editor.boundary()
            for (var i=0;i<outline.length;++i) {
                var p=editor.manager.sceneToView(Qt.point(outline[i].x,outline[i].y))
                if (i===0) c.moveTo(p.x,p.y)
                else c.lineTo(p.x,p.y)
            }
            c.closePath()
            c.strokeStyle="white"; c.lineWidth=4; c.stroke()
            c.strokeStyle="black"; c.lineWidth=2; c.stroke()
        }
    }
    Text { anchors.centerIn: parent; text: editor.message; visible: !!text; color: "black"; style: Text.Outline; styleColor: "white" }
    MultiPointTouchArea { anchors.fill: parent; z: 1; mouseEnabled: false }
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        property bool tracking: false
        property bool exceeded: false
        property point last
        function append(x,y) {
            last=Qt.point(x,y)
            if (editor.points.length>=4096) exceeded=true
            else editor.points.push(editor.manager.viewToScene(last))
            preview.requestPaint()
        }
        onPressed: function(m) {
            tracking=!!editor.manager && m.source===Qt.MouseEventNotSynthesized
            if (tracking) {
                editor.message=""; exceeded=false; editor.points=[]; append(m.x,m.y)
                var near=editor.manager.viewToScene(Qt.point(m.x+9,m.y))
                editor.smoothingReach=Math.hypot(near.x-editor.points[0].x,near.y-editor.points[0].y)
            }
        }
        onPositionChanged: function(m) {
            if (tracking && pressed && Math.hypot(m.x-last.x,m.y-last.y)>=2) append(m.x,m.y)
        }
        onCanceled: { tracking=false; editor.points=[]; preview.requestPaint() }
        onReleased: function(m) {
            if (!tracking) return
            tracking=false
            if (Math.hypot(m.x-last.x,m.y-last.y)>0) append(m.x,m.y)
            var coords=exceeded ? [] : Geometry.fillPath(editor.boundary(),1,editor.fillPercent<100)
            if (coords.length && editor.pen && ink.commitWithPen(editor.host.controller,editor.manager,coords,fill.inkPen)) {
                editor.finished()
            } else {
                editor.points=[]; preview.requestPaint()
                editor.message="Trace a smaller closed area"
            }
        }
    }
}
