import atcoder/extra/geometry/geometry

type Lattice = tuple[x,y:int]
func orient(a,b,c:Lattice):int =
  (b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x)
func onSegment(a,b,p:Lattice):bool =
  orient(a,b,p)==0 and p.x in min(a.x,b.x)..max(a.x,b.x) and
    p.y in min(a.y,b.y)..max(a.y,b.y)
func reference(a,b,c,d:Lattice):bool =
  if onSegment(a,b,c) or onSegment(a,b,d) or onSegment(c,d,a) or onSegment(c,d,b):
    return true
  let (o1,o2,o3,o4) = (orient(a,b,c),orient(a,b,d),orient(c,d,a),orient(c,d,b))
  o1*o2 < 0 and o3*o4 < 0
proc convert(p:Lattice, offset:int):Point[float] =
  point(float(p.x+offset),float(p.y-offset))

var grid: seq[Lattice]
for x in -1..1:
  for y in -1..1: grid.add (x,y)
for offset in [0,17]:
  for a in grid:
    for b in grid:
      let s = segment(convert(a,offset),convert(b,offset))
      for c in grid:
        doAssert intersect(s,convert(c,offset)) == onSegment(a,b,c)
        for d in grid:
          let t = segment(convert(c,offset),convert(d,offset))
          doAssert intersects(s,t) == reference(a,b,c,d)
echo "13122 segment pairs and 1458 point predicates on two translated lattices"
