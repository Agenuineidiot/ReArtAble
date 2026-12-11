import QtQuick
import QtQuick.Window
import "LassoGeometry.js" as Geometry
import Move.Bezier 1.0

Item {
    id: editor
    property var host
    property var pen
    property var manager: host ? host.tileManager : null
    readonly property var pageId: manager ? manager.pageId : null
    property bool drawing: false
    property string shape: ""
    property int fillPercent: 0
    property var paletteProfile
    FillPen { id: fill; pen: editor.pen; fillPercent: editor.fillPercent; paletteProfile: editor.paletteProfile }
    property point center
    property real rx: 1
    property real ry: 1
    property real angle: 0
    property var dragTiming: null
    function timingSource() {
        for (var item=editor.parent; item; item=item.parent)
            if (item.objectName==="shapeTimingPageLoader") return item.timingFramebuffer
        return null
    }
    function recordGap(series,now) {
        if (series.last) {
            var gap=now-series.last
            if (gap>=100) series.stalls++
            series.max=Math.max(series.max,gap)
        }
        series.last=now
        series.count++
    }
    Connections {
        target: editor.dragTiming ? editor.timingSource() : null
        function onFramebufferUpdated() {
            if (editor.dragTiming) editor.recordGap(editor.dragTiming.panel,Date.now())
        }
    }
    Connections {
        target: editor.dragTiming ? editor.Window.window : null
        function onFrameSwapped() {
            if (editor.dragTiming) { editor.dragTiming.frames++; editor.recordGap(editor.dragTiming.frame,Date.now()) }
        }
    }
    function finishTiming() {
        var t=dragTiming
        if (!t) return
        dragTiming=null
        console.info("shape-drag",t.grip,"ms",Date.now()-t.start,"moves",t.moves,
                     "maxMoveGapMs",t.maxGap,"updates",t.updates,"paints",t.paints,"windowFrames",t.frames,
                     "inputGaps100ms",t.inputStalls,"frameGaps100ms",t.frame.stalls,"maxFrameGapMs",t.frame.max,
                     "fbSignals",t.panel.count,"fbGaps100ms",t.panel.stalls,"maxFbGapMs",t.panel.max)
    }
    property int shapeGrip: -1
    property point previewOffset: Qt.point(0,0)
    Timer {
        id: resizeFrame
        interval: 32
        onTriggered: if (editor.drawing && dragArea.tracking) dragArea.applyPending()
    }
    function settleShape() {
        resizeFrame.stop()
        if (shape && nodes.length) {
            previewOffset=Qt.point(0,0)
            updateShape()
        }
    }
    function startShape(kind) { start(); shape = kind }
    function rotated(x,y) {
        return Qt.point(x*Math.cos(angle)-y*Math.sin(angle),x*Math.sin(angle)+y*Math.cos(angle))
    }
    property var renderedGrips: []
    function updateShape() {
        if (dragTiming) dragTiming.updates++
        var ellipse = shape === "Circle" || shape === "Oval"
        var count = ellipse ? 8 : parseInt(shape)
        var k = ellipse ? 4/3*Math.tan(Math.PI/(2*count)) : 0
        var outline = []
        for (var i=0; i<count; ++i) {
            var t=2*Math.PI*i/count + (count === 4 ? -Math.PI/4 : -Math.PI/2)
            var p=rotated(rx*Math.cos(t),ry*Math.sin(t))
            var d=rotated(-k*rx*Math.sin(t),k*ry*Math.cos(t))
            outline.push({x:center.x+p.x,y:center.y+p.y,dx:d.x,dy:d.y})
        }
        renderedGrips=handles()
        nodes=outline.concat([outline[0]])
        repaint()
    }
    function handles() {
        var local=[Qt.point(0,0),rotated(rx,0)]
        if (shape === "Oval") local.push(rotated(0,ry))
        return local.map(p=>manager.sceneToView(Qt.point(center.x+p.x,center.y+p.y)))
    }
    property bool failed: false
    property var nodes: []
    property int selected: -1
    onManagerChanged: cancel()
    onPageIdChanged: cancel()
    onVisibleChanged: if (!visible) cancel()
    function cancel() {
        finishTiming()
        resizeFrame.stop()
        previewOffset=Qt.point(0,0)
        shape=""; shapeGrip=-1
        drawing = false
        nodes = []
        selected = -1
        failed = false
    }
    function start() { cancel(); drawing = true }
    function finish() {
        if (nodes.length < 2) return
        if (!host || !host.controller || !manager) { failed = true; return }
        var coords = []
        for (var n of nodes) coords.push(n.x, n.y, n.dx, n.dy)
        if (shape && fillPercent) {
            var boundary = Geometry.shapeBoundary(nodes)
            var interior = Geometry.fillPath(boundary, 1, fillPercent < 100)
            if (!pen || !interior.length || !ink.commitWithPen(host.controller, manager, interior, fill.inkPen)) {
                failed = true
                return
            }
            cancel()
            return
        }
        if (pen && ink.commitWithPen(host.controller, manager, coords, pen)) cancel()
        else failed = true
    }
    BezierInk { id: ink }
    function view(n, side) {
        return manager.sceneToView(Qt.point(n.x + side*n.dx, n.y + side*n.dy))
    }
    readonly property real gripGap: 32
    readonly property bool showGrips: nodes.length > 1 && selected >= 0 && selected < nodes.length
    function grip(n, side) {
        var c=view(n,0), p=view(n,side)
        var x=p.x-c.x, y=p.y-c.y, length=Math.hypot(x,y)
        return Qt.point(p.x+gripGap*(length ? x/length : side),
                        p.y+gripGap*(length ? y/length : 0))
    }
    property int viewportRevision: 0
    function previewBounds() {
        var page=Qt.rect(0,0,width,height)
        if (!shape || !manager || !nodes.length) return page
        var left=width, top=height, right=0, bottom=0
        function include(p) {
            left=Math.min(left,p.x); right=Math.max(right,p.x)
            top=Math.min(top,p.y); bottom=Math.max(bottom,p.y)
        }
        // Cubic segments stay inside the convex hull of their control points.
        for (var n of nodes) {
            include(view(n,1))
            include(view(n,-1))
        }
        for (var grip of renderedGrips) include(grip)
        var x=Math.max(0,Math.floor((left-12)/64)*64)
        var y=Math.max(0,Math.floor((top-12)/64)*64)
        var r=Math.min(width,Math.ceil((right+12)/64)*64)
        var b=Math.min(height,Math.ceil((bottom+12)/64)*64)
        return Qt.rect(x,y,Math.max(1,r-x),Math.max(1,b-y))
    }
    readonly property rect paperPreviewBounds: { viewportRevision; return previewBounds() }
    function repaint() { if (preview.item) preview.item.requestPaint() }
    Connections {
        target: editor.manager
        function onTransformChanged() { if (editor.shape && editor.nodes.length) editor.renderedGrips=editor.handles(); editor.viewportRevision++; editor.repaint() }
        function onViewportSizeChanged() { if (editor.shape && editor.nodes.length) editor.renderedGrips=editor.handles(); editor.viewportRevision++; editor.repaint() }
    }
    Loader {
        id: preview
        x: editor.paperPreviewBounds.x
        y: editor.paperPreviewBounds.y
        width: editor.paperPreviewBounds.width
        height: editor.paperPreviewBounds.height
        transform: Translate { x: editor.previewOffset.x; y: editor.previewOffset.y }
        active: editor.drawing
        sourceComponent: Canvas {
            onPaint: {
                if (editor.dragTiming) editor.dragTiming.paints++
                var c = getContext("2d")
                c.setTransform(1,0,0,1,0,0)
                c.clearRect(0,0,width,height)
                c.translate(-preview.x,-preview.y)
                if (!manager || !nodes.length) return
                function dot(p,r,fill) {
                    c.beginPath(); c.arc(p.x,p.y,r,0,2*Math.PI)
                    c.fillStyle=fill; c.fill(); c.strokeStyle="black"; c.lineWidth=2; c.stroke()
                }
                var p = view(nodes[0],0)
                c.beginPath(); c.moveTo(p.x,p.y)
                for (var i=1;i<nodes.length;i++) {
                    var a=view(nodes[i-1],1), b=view(nodes[i],-1)
                    p=view(nodes[i],0); c.bezierCurveTo(a.x,a.y,b.x,b.y,p.x,p.y)
                }
                c.strokeStyle="white"; c.lineWidth=5; c.stroke()
                c.strokeStyle="black"; c.lineWidth=3; c.stroke()
                if (shape) {
                    for (var hpos of renderedGrips) dot(hpos,7,"white")
                    return
                }
                if (showGrips) {
                    var n=nodes[selected], h=grip(n,1), t=grip(n,-1)
                    c.beginPath(); c.moveTo(h.x,h.y); c.lineTo(t.x,t.y)
                    c.strokeStyle="#808080"; c.lineWidth=2; c.stroke()
                    dot(h,10,"white"); dot(t,10,"white")
                }
                for (var k=0;k<nodes.length;k++) dot(view(nodes[k],0),11,k===selected?"#888888":"white")
            }
        }
    }
    MultiPointTouchArea {
        anchors.fill: parent
        z: 1
        enabled: editor.drawing
        mouseEnabled: false
    }
    MouseArea {
        id: dragArea
        anchors.fill: parent
        enabled: editor.drawing
        preventStealing: true
        // On the Move the Marker posts native mouse events. Qt Quick also
        // synthesizes mouse events from fingers on the separate touch device.
        property bool tracking: false
        property bool dragging: false
        property int side: 0
        property bool added: false
        property point press
        property point offset
        function hit(p,x,y) { return Math.hypot(p.x-x,p.y-y) <= 14 }
        onPressed: function(mouse) {
            tracking = !!manager && mouse.source === Qt.MouseEventNotSynthesized
            if (tracking) begin(mouse.x, mouse.y)
        }
        property point dragOrigin
        property bool canTranslate: false
        property point pendingCursor
        function applyLatest() {
                var cursor=manager.viewToScene(pendingCursor)
                var vx=cursor.x-center.x, vy=cursor.y-center.y
                if (shapeGrip===0) center=Qt.point(cursor.x+offset.x,cursor.y+offset.y)
                else if (shapeGrip===1) {
                    if (Math.hypot(vx,vy)<1) return
                    var fiveDegrees = Math.PI / 36
                    angle = Math.round(Math.atan2(vy,vx) / fiveDegrees) * fiveDegrees
                    rx=Math.hypot(vx,vy)
                    if (shape!=="Oval") ry=rx
                } else ry=Math.max(1,Math.abs(-vx*Math.sin(angle)+vy*Math.cos(angle)))
                if (shapeGrip===0 && canTranslate) {
                    var screen=manager.sceneToView(center)
                    editor.previewOffset=Qt.point(screen.x-dragOrigin.x,screen.y-dragOrigin.y)
                } else editor.updateShape()
        }
        function applyPending() {
            if (shape && shapeGrip>=0) applyLatest()
            else if (!shape && selected>=0 && dragging) applyCurveDrag(pendingCursor)
        }
        function endDrag() {
            if (resizeFrame.running) {
                resizeFrame.stop()
                if (tracking) applyPending()
            }
            editor.finishTiming()
            if (tracking && shape && shapeGrip>=0) editor.settleShape()
            tracking=false
        }
        onReleased: endDrag()
        onCanceled: endDrag()
        function begin(x,y) {
            var s=manager.viewToScene(Qt.point(x,y))
            if (shape) {
                shapeGrip=-1
                if (!nodes.length) {
                    center=s; angle=0
                    var edge=manager.viewToScene(Qt.point(x+48,y))
                    rx=ry=Math.hypot(edge.x-s.x,edge.y-s.y)
                    updateShape()
                } else {
                    var grips=handles()
                    for (var j=0;j<grips.length;++j)
                        if (hit(grips[j],x,y)) { shapeGrip=j; break }
                }
                if (shapeGrip>=0) editor.dragTiming={grip:shapeGrip,start:Date.now(),last:0,maxGap:0,inputStalls:0,frame:{last:0,stalls:0,max:0,count:0},panel:{last:0,stalls:0,max:0,count:0},moves:0,updates:0,paints:0,frames:0}
                dragOrigin=manager.sceneToView(center)
                // A clipped canvas cannot reveal ink outside its original bounds.
                // Redraw such shapes when translating them back into view.
                canTranslate=shapeGrip===0 && nodes.every(function(n) {
                    return [-1,0,1].every(function(side) {
                        var p=view(n,side)
                        return p.x>=12 && p.x<=width-12 && p.y>=12 && p.y<=height-12
                    })
                }) && handles().every(function(p) {
                    return p.x>=12 && p.x<=width-12 && p.y>=12 && p.y<=height-12
                })
                offset=Qt.point(center.x-s.x,center.y-s.y)
                return
            }
            press=Qt.point(x,y); added=false; side=0; dragging=false
            var nearest=22, anchor=-1
            if (showGrips) {
                var n=nodes[selected]
                for (var sign of [1,-1]) {
                    var h=grip(n,sign)
                    var distance=Math.hypot(h.x-x,h.y-y)
                    if (distance <= nearest) {
                        nearest=distance
                        side=sign
                        offset=Qt.point(h.x-x,h.y-y)
                    }
                }
            }
            for (var i=nodes.length-1;i>=0;i--) {
                var point=view(nodes[i],0)
                var gap=Math.hypot(point.x-x,point.y-y)
                if (gap < nearest || (gap === nearest && !side && anchor < 0)) {
                    nearest=gap; anchor=i; side=0
                }
            }
            if (side) return
            if (anchor >= 0) {
                selected=anchor; offset=Qt.point(nodes[anchor].x-s.x,nodes[anchor].y-s.y)
                repaint(); return
            }
            if (nodes.length >= 256) { selected=-1; repaint(); return }
            nodes=nodes.concat([{x:s.x,y:s.y,dx:0,dy:0,manual:false}])
            selected=nodes.length-1; side=1; added=true
            updateTangent(selected-1)
            updateTangent(selected)
            offset=Qt.point(0,0); repaint()
        }
        function updateTangent(i) {
            if (i<0 || i>=nodes.length || nodes.length<2 || nodes[i].manual) return
            var n=nodes[i], prev=nodes[Math.max(0,i-1)], next=nodes[Math.min(nodes.length-1,i+1)]
            var x=next.x-prev.x, y=next.y-prev.y
            var scale=1/3
            if (i>0 && i+1<nodes.length) {
                // Aim along the chord between neighbors, limiting reach on short segments.
                var chord=Math.hypot(x,y)
                var shorter=Math.min(Math.hypot(n.x-prev.x,n.y-prev.y),Math.hypot(next.x-n.x,next.y-n.y))
                scale=chord ? Math.min(1/6,shorter/(3*chord)) : 0
            }
            n.dx=x*scale; n.dy=y*scale
        }
        onPositionChanged: function(mouse) {
            if (!tracking || !pressed || mouse.source !== Qt.MouseEventNotSynthesized) return
            if (shape) {
                if (shapeGrip<0) return
                var t=editor.dragTiming
                if (t) {
                    var now=Date.now()
                    if (t.moves && now-t.last>=100) t.inputStalls++
                    if (t.moves) t.maxGap=Math.max(t.maxGap,now-t.last)
                    t.last=now; t.moves++
                }
                pendingCursor=Qt.point(mouse.x,mouse.y)
                if (!resizeFrame.running) resizeFrame.start()
                return
            }
            if (selected<0) return
            var pos=Qt.point(mouse.x, mouse.y)
            if (!dragging) {
                // A small movement on pen lift is still a tap. Only a deliberate
                // drag should take a newly placed tangent out of automatic mode.
                var threshold=added ? Math.max(16,Qt.styleHints.startDragDistance) : 2
                if (Math.hypot(pos.x-press.x,pos.y-press.y)<threshold) return
                dragging=true
            }
            pendingCursor=pos
            if (!resizeFrame.running) resizeFrame.start()
        }
        function applyCurveDrag(pos) {
            var n=nodes[selected], s=manager.viewToScene(pos)
            if (side && !added) {
                var c=view(n,0), x=pos.x+offset.x-c.x, y=pos.y+offset.y-c.y
                var length=Math.hypot(x,y)
                var scale=length ? Math.max(0,length-gripGap)/length : 0
                s=manager.viewToScene(Qt.point(c.x+x*scale,c.y+y*scale))
                n.dx=side*(s.x-n.x); n.dy=side*(s.y-n.y)
            } else if (added) {
                n.dx=s.x-n.x; n.dy=s.y-n.y
            } else {
                n.x=s.x+offset.x; n.y=s.y+offset.y
                for (var i=selected-1;i<=selected+1;i++) updateTangent(i)
            }
            if (side) n.manual=true
            repaint()
        }
    }
}
