function smoothBoundary(points, reach) {
    // A symmetric filter has no trailing lag. Keep the endpoints of the
    // hand-drawn portion fixed so the straight closing edge meets the pen.
    return points.map(function(p,i) {
        if (!i || i+1===points.length || !(reach>0)) return p
        var x=0, y=0, total=1
        for (var side of [-1,1]) {
            var distance=0, prev=p
            for (var j=i+side;j>=0 && j<points.length;j+=side) {
                var q=points[j]
                distance+=Math.hypot(q.x-prev.x,q.y-prev.y)
                if (distance>=reach) break
                var weight=1-distance/reach
                x+=(q.x-p.x)*weight; y+=(q.y-p.y)*weight
                total+=weight; prev=q
            }
        }
        return {x:p.x+x/total,y:p.y+y/total}
    })
}
function fillPath(vertices, spacing, singlePass) {
    if (vertices.length < 3 || vertices.length > 4096 || !(spacing > 0)) return []
    var edges = [], rows = new Map(), coords = []
    var crossings = 0
    for (var i = 0; i < vertices.length; ++i) {
        var a = vertices[i], b = vertices[(i + 1) % vertices.length]
        edges.push([])
        if (!isFinite(a.x) || !isFinite(a.y) || Math.abs(a.x)>1e7 || Math.abs(a.y)>1e7) return []
        var low = Math.min(a.y,b.y), high = Math.max(a.y,b.y)
        for (var row = Math.ceil(low/spacing); row < Math.ceil(high/spacing); ++row) {
            if (++crossings > 12000) return []
            var y = row * spacing, t = (y-a.y)/(b.y-a.y)
            var event = {edge:i, t:t, x:a.x+t*(b.x-a.x), y:y}
            if (!rows.has(row)) rows.set(row, [])
            rows.get(row).push(event)
        }
    }
    var spans = 0
    for (var hits of rows.values()) {
        if (hits.length % 2) return []
        hits.sort((a,b)=>a.x-b.x)
        for (var j=0; j<hits.length; j+=2) {
            var left=hits[j], right=hits[j+1]
            if (right.x <= left.x) continue
            left.end = right
            edges[left.edge].push(left)
            if (singlePass) {
                right.end=left
                edges[right.edge].push(right)
            }
            ++spans
        }
    }
    if (!spans) return []
    if (singlePass) return weaveSpans(vertices, edges)
    function anchor(x,y) { coords.push(x,y,0,0) }
    for (var k=0;k<edges.length;++k) {
        anchor(vertices[k].x,vertices[k].y)
        edges[k].sort((a,b)=>a.t-b.t)
        for (var hit of edges[k]) {
            anchor(hit.x,hit.y); anchor(hit.end.x,hit.y); anchor(hit.x,hit.y)
        }
    }
    anchor(vertices[0].x,vertices[0].y)
    return coords
}

// Pair consecutive span ends around the boundary. Alternating a span with
// one of these boundary arcs makes closed loops. The perimeter joins them
// into one ink stroke, including when a row has several disjoint intervals.
function weaveSpans(vertices, edges) {
    var rim=[], ends=[], coords=[]
    for (var i=0;i<edges.length;++i) {
        rim.push(vertices[i])
        edges[i].sort((a,b)=>a.t-b.t)
        for (var hit of edges[i]) {
            hit.index=rim.length
            hit.order=ends.length
            ends.push(hit)
            rim.push(hit)
        }
    }
    function add(p) {
        var n=coords.length
        if (!n || coords[n-4]!==p.x || coords[n-3]!==p.y) coords.push(p.x,p.y,0,0)
    }
    for (var p of rim) {
        add(p)
        if (!p.end || p.visited) continue
        var current=p
        do {
            var far=current.end
            current.visited=far.visited=true
            add(far)
            var step=far.order%2 ? -1 : 1
            current=ends[far.order+step]
            for (var k=far.index;k!==current.index;) {
                k+=step
                add(rim[k])
            }
        } while (current!==p)
    }
    add(rim[0])
    return coords
}

// Sample the same cubic segments used by the shape preview and outline.
function shapeBoundary(nodes) {
    var points = []
    for (var i=1; i<nodes.length; ++i) {
        var a=nodes[i-1], b=nodes[i]
        var curved=a.dx || a.dy || b.dx || b.dy
        var steps=curved ? Math.min(256, Math.max(4, Math.ceil(Math.sqrt(Math.hypot(b.x-a.x,b.y-a.y))))) : 1
        for (var j=0; j<steps; ++j) {
            var t=j/steps, u=1-t
            points.push({x:u*u*u*a.x+3*u*u*t*(a.x+a.dx)+3*u*t*t*(b.x-b.dx)+t*t*t*b.x,
                         y:u*u*u*a.y+3*u*u*t*(a.y+a.dy)+3*u*t*t*(b.y-b.dy)+t*t*t*b.y})
        }
    }
    return points
}
