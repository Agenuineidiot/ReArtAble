import QtQuick
import com.remarkable
import xofm.libs.toolbar

Item {
    id: editor
    property var pen
    property int fillPercent: 100
    property var paletteProfile
    property alias inkPen: fillPen
    PenColorModel {
        id: palette
        tool: editor.pen ? editor.pen.tool : 15
        colorProfile: editor.paletteProfile
    }
    QtObject {
        id: fillPen
        readonly property bool endpointFill: editor.fillPercent < 100
        readonly property int tool: editor.fillPercent===100 ? 15 : 21
        readonly property int color: editor.fillPercent===100 && editor.pen ? editor.pen.color : 9
        readonly property double colorCode: {
            if (!editor.pen) return 0
            var rgb=Number(editor.pen.colorCode) & 0xffffff
            if (editor.fillPercent<100 && editor.pen.color!==9) {
                var c=palette.displayColor(editor.pen.color,editor.pen.colorCode)
                rgb=(Math.round(c.r*255)<<16)|(Math.round(c.g*255)<<8)|Math.round(c.b*255)
            }
            return ((Math.round(editor.fillPercent*255/100)<<24)|rgb)>>>0
        }
        readonly property real thickness: 1
    }
}

