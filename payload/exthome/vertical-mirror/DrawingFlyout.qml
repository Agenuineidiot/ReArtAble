import QtQuick
import QtQuick.Window

Item {
    id: probe
    required property Item page
    property Item controls
    signal toolChosen(string name)
    property Item penButton
    property bool expanded: false
    readonly property Item windowRoot: page.Window.window ? page.Window.window.contentItem : null
    parent: windowRoot
    z: 10002
    function scan(item, result, inToolbar) {
        if (!item || !item.visible || item === probe) return
        var type = String(item).split("(")[0]
        var name = item.objectName || ""
        inToolbar = inToolbar || /^Toolbar(_QML|\()/.test(type)
        var nativeButton = inToolbar && /^ToolButton(_QML|\()/.test(type)
        if (nativeButton || /toolbar|pentool|writingtool/i.test(type+" "+name)) {
            if (result.names.indexOf(type) < 0) result.names.push(type)
            var rank = nativeButton ? 4 : /^PenTool/.test(type) ? 3 : /^WritingTool/.test(type) ? 2 : /^ToolbarTool/.test(type) ? 1 : 0
            if (rank > result.rank && item.width >= 20 && item.height >= 20 &&
                item.width <= 160 && item.height <= 160) {
                result.hit=item; result.rank=rank
            }
        }
        for (var i=0; i<item.children.length; ++i) scan(item.children[i], result, inToolbar)
    }
    function findPen(item) {
        var result = {hit:null, rank:0, names:[]}
        scan(item,result,false)
        console.info("drawing toolbar candidates",result.names.join(","),"anchor",String(result.hit))
        return result.hit
    }
    Timer {
        property int attempts: 0
        interval: 750; repeat: true
        running: !!probe.windowRoot && probe.page.visible && !probe.penButton && attempts < 4
        onTriggered: { ++attempts; probe.penButton=probe.findPen(probe.windowRoot) }
    }
    readonly property var layout: {
        var p=penButton, w=windowRoot
        if (!w || !page.visible) return null
        if (!p && controls && controls.visible) {
            var placement = controls.placement
            var center = controls.mapToItem(w,controls.width/2-22,46)
            return {x:center.x,y:center.y,angle:placement.a,size:44,menuX:-60,menuY:46}
        }
        if (!p || !p.visible) return null
        for (var n=p;n;n=n.parent) { n.x;n.y;n.width;n.height;n.rotation;n.scale }
        for (n=page;n;n=n.parent) { n.x;n.y;n.width;n.height;n.rotation;n.scale }
        var corners=[page.mapFromItem(w,0,0),page.mapFromItem(w,w.width,0),page.mapFromItem(w,0,w.height),page.mapFromItem(w,w.width,w.height)]
        var xs=corners.map(v=>v.x), ys=corners.map(v=>v.y)
        var l=Math.min.apply(null,xs),r=Math.max.apply(null,xs),t=Math.min.apply(null,ys),b=Math.max.apply(null,ys)
        var a=page.mapFromItem(p,p.width/2,p.height/2)
        if(a.x<l || a.x>r || a.y<t || a.y>b) return null
        var side=Math.min(a.x-l,r-a.x)<Math.min(a.y-t,b-a.y)
        var size=Math.max(42,Math.min(72,Math.min(p.width,p.height)))
        var dx=side ? (a.x<(r+l)/2 ? 1:-1):0
        var dy=side ? 0:(a.y<(b+t)/2 ? 1:-1)
        var x=Math.max(l,Math.min(r-size,a.x+dx*(p.width/2+size/2+4)-size/2))
        var y=Math.max(t,Math.min(b-size,a.y+dy*(p.height/2+size/2+4)-size/2))
        var origin=page.mapToItem(w,x,y), next=page.mapToItem(w,x+1,y)
        return {x:origin.x,y:origin.y,angle:Math.atan2(next.y-origin.y,next.x-origin.x)*180/Math.PI,
                size:size,menuX:Math.max(l-x,Math.min(r-x-164,dx<0 ? -168 : (dx>0 ? size+4 : 0))),
                menuY:Math.max(t-y,Math.min(b-y-132,dy<0 ? -136 : (dy>0 ? size+4 : 0)))}
    }
    visible: !!layout
    onVisibleChanged: if (!visible) expanded=false
    x: layout ? layout.x:0; y: layout ? layout.y:0
    width: layout ? layout.size:48; height: width
    transformOrigin: Item.TopLeft
    rotation: layout ? layout.angle:0
    Rectangle {
        anchors.fill: parent; radius: 6; border.color:"#888"; color:probe.expanded ? "black":"white"
        Canvas {
            anchors.centerIn:parent; width:30;height:30
            property bool selected:probe.expanded
            onSelectedChanged:requestPaint()
            onPaint:{
                var c=getContext("2d"); c.clearRect(0,0,30,30); c.strokeStyle=selected?"white":"black"; c.lineWidth=2
                c.beginPath(); c.moveTo(15,3); c.lineTo(15,27)
                c.moveTo(3,22); c.bezierCurveTo(11,22,5,11,12,8)
                c.moveTo(27,22); c.bezierCurveTo(19,22,25,11,18,8); c.stroke()
            }
        }
        MouseArea { anchors.fill:parent; onClicked:probe.expanded=!probe.expanded }
    }
    Rectangle {
        visible:probe.expanded; x:layout ? layout.menuX:0; y:layout ? layout.menuY:0
        width:164;height:132; color:"white";radius:6;border.color:"#777"
        Column {
            Repeater {
                model:["Symmetry","Lazy Pen","Bézier"]
                delegate: Item {
                    width:164;height:44
                    Text { x:14; anchors.verticalCenter:parent.verticalCenter; text:modelData; font.pixelSize:18;color:"black" }
                    Rectangle { visible:index<2; x:12;y:43;width:140;height:1;color:"#bbb" }
                    MouseArea { anchors.fill:parent; onClicked:{ probe.expanded=false;probe.toolChosen(modelData) } }
                }
            }
        }
    }
}