// divisions is the number of square cells along the shorter page dimension.
function gridLines(rect, divisions) {
    if (!rect || ![rect.x,rect.y,rect.width,rect.height].every(Number.isFinite) ||
        !(rect.width>0 && rect.height>0) || divisions<2 || divisions>32 ||
        divisions!==Math.floor(divisions)) return []
    var step=Math.min(rect.width,rect.height)/divisions
    var lines=[]
    function axis(span,vertical) {
        var cells=Math.round(span/step)
        // Center the lattice; a partial cell at either end has equal width.
        var first=(span-(cells-2)*step)/2
        for (var i=0;i<cells-1;i++) {
            var offset=first+i*step
            var x=rect.x+(vertical ? offset : 0)
            var y=rect.y+(vertical ? 0 : offset)
            lines.push([x,y,0,0,vertical ? x : x+rect.width,vertical ? y+rect.height : y,0,0])
        }
    }
    if (Math.max(rect.width,rect.height)/step>512) return []
    axis(rect.width,true)
    axis(rect.height,false)
    return lines
}
