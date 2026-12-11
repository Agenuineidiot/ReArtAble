import QtQuick
import QtQuick.Window
import Qt.labs.settings as Config

Item {
    id: tool
    property bool tether: false
    property var host
    property int lag: 0
    property bool failed: false

    Config.Settings {
        id: settings
        fileName: "/run/rm-lazy-pen/selection.ini"
    }
    function selectMode(value) {
        settings.setValue("mode", value)
        settings.sync()
        var check = new XMLHttpRequest()
        check.open("GET", "file:///run/rm-lazy-pen/selection.ini", false)
        check.send()
        failed = !check.responseText.split(/\r?\n/).includes("mode=" + value)
        if (!failed) lag = value
    }
    function toggleTether() {
        tether = !tether
        settings.setValue("tether", tether)
        settings.sync()
        guide.visible = false
    }
    Timer {
        interval: 40
        repeat: true
        running: tool.visible && tool.tether && tool.lag > 0
        onRunningChanged: if (!running) guide.visible=false
        onTriggered: {
            var root = tool.Window.window ? tool.Window.window.contentItem : null
            if (!root) return
            var req = new XMLHttpRequest()
            req.open("GET", "file:///run/rm-lazy-pen/tether", false)
            req.send()
            var fields = req.responseText.trim().split(/\s+/)
            if (fields.length !== 5 || fields[0] !== "1") { guide.visible=false; return }
            var a=tool.mapFromItem(root, Number(fields[1])*root.width/1000000, Number(fields[2])*root.height/1000000)
            var b=tool.mapFromItem(root, Number(fields[3])*root.width/1000000, Number(fields[4])*root.height/1000000)
            guide.x=b.x; guide.y=b.y
            guide.width=Math.hypot(a.x-b.x,a.y-b.y)
            guide.rotation=Math.atan2(a.y-b.y,a.x-b.x)*180/Math.PI
            guide.visible=guide.width>2
        }
    }
    Item {
        id: guide
        visible: false
        enabled: false
        transformOrigin: Item.TopLeft
        Repeater {
            model: 24
            Rectangle {
                x: index*8; y: -1
                width: Math.max(0,Math.min(5,guide.width-x))
                height: 2
                color: "#808080"
            }
        }
    }
    Component.onCompleted: { tether=settings.value("tether",false) === true || settings.value("tether",false) === "true"; selectMode(0) }
    onVisibleChanged: if (!visible && lag) selectMode(0)
    Component.onDestruction: if (lag) selectMode(0)
}