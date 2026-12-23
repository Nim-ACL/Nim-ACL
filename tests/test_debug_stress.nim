import std/[options,random,sequtils]
import atcoder/extra/debug/[stress_test,shrink_case]

proc generate(rng: var Rand): seq[int] = rng.randomArray(12, -10..10, boundaryValues)
proc proper(xs: seq[int]): seq[int] = xs
proc broken(xs: seq[int]): seq[int] = xs & @[0]
let f = stressTest(generate,broken,proper,seed=865).get
doAssert f.difference == "length at [12]" and replayInput(generate,865,f.trial) == f.input
let check = proc(input, expected, actual: seq[int]): string =
  if actual.len == expected.len+1 and actual[0..<input.len] == expected: "" else: "invalid"
doAssert stressTest(generate,broken,proper,20,865,compare=check).isNone

let s = shrinkString("a!bb!",proc(s:string):bool = '!' in s)
doAssert s.value == "!"
let q = shrinkSeq(@[("query",7),("update",3),("query",9)],
  proc(a:seq[(string,int)]):bool = a.anyIt(it[0] == "update"))
doAssert q.value == @[("update",3)]
let reduced = shrinkSeq(@[low(int),2],
  proc(values:seq[int]):bool = values.anyIt(it<0), simpler=smallerInt)
doAssert reduced.value == @[-1]
let original: GraphCase = (5,@[(0,1),(1,2),(2,3),(3,4)])
proc tree(g:GraphCase):bool =
  if g.n <= 0 or g.edges.len != g.n-1: return false
  var visited = newSeq[bool](g.n)
  var stack = @[0]
  visited[0] = true
  while stack.len != 0:
    let v = stack.pop()
    for e in g.edges:
      let next = if e.src == v: e.dst elif e.dst == v: e.src else: -1
      if next >= 0 and not visited[next]:
        visited[next] = true
        stack.add next
  visited.allIt(it)
let smallest = shrinkGraph(original,proc(g:GraphCase):bool = g.n >= 2,tree)
doAssert smallest.value == (2,@[(0,1)]) and tree(smallest.value)
