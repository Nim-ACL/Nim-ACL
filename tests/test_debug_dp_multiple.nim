import atcoder/extra/debug/dp_trace
when defined(naclTraceDP):
  import std/[json, os]

proc run(tracked: static[bool]): tuple[a: array[3,int], b: array[2,array[2,int]], order: string] =
  var a = [2,0,0]
  var b = [[0,1],[0,0]]
  var order = ""
  var picked = false
  proc ix(label:char, x:int): int =
    order.add label
    x
  proc chmax(x:var int,y:int) =
    picked = y >= x
    if picked: x = y
  when tracked:
    when defined(naclTraceDP):
      var trace = initDPTrace(10)
    traceDP(trace,(a,b)):
      a[ix('a',1)] = b[ix('b',0)][ix('c',1)] + a[ix('d',0)]
      b[ix('e',1)][ix('f',0)] += a[ix('g',1)]
    traceDPSelect(trace,(a,b),picked):
      chmax(a[ix('h',2)], candidateDP(b[ix('i',1)][ix('j',0)] + a[ix('k',1)]))
    when defined(naclTraceDP):
      doAssert trace.updates.len == 3
      doAssert trace.updates[0].key == "a[1]"
      doAssert trace.updates[0].reads[0].key == "b[0][1]"
      doAssert trace.updates[1].key == "b[1][0]"
      doAssert trace.updates[1].reads[^1].version == 1
      doAssert trace.updates[2].key == "a[2]"
      doAssert trace.updates[2].selectionKnown
      doAssert trace.updates[2].selectedDependencies == @[2,1]
      let exported = trace.exportExecution()
      doAssert exported.events[2].selectedDependencies == @[2,1]
  else:
    a[ix('a',1)] = b[ix('b',0)][ix('c',1)] + a[ix('d',0)]
    b[ix('e',1)][ix('f',0)] += a[ix('g',1)]
    chmax(a[ix('h',2)], b[ix('i',1)][ix('j',0)] + a[ix('k',1)])
  (a,b,order)
let expected = run(false)
doAssert expected.a == [2,3,6] and expected.b == [[0,1],[3,0]]
doAssert run(true) == expected

block:
  var left = [1, 0]
  var right = [2, 0]
  traceDPFile((left,right)):
    left[1] = right[0] + left[0]
    right[1] = left[1]
  doAssert right[1] == 3
  when defined(naclTraceDP):
    let payload = parseFile("dp.trace.json")
    doAssert payload["events"][0]["key"].getStr == "left[1]"
    doAssert payload["events"][1]["dependencies"][0].getInt == 1
    removeFile("dp.trace.json")
