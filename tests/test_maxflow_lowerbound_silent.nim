import std/[options, os, osproc, streams]
import atcoder/extra/graph/maxflow_lowerbound

proc checkFlows() =
  block feasibleMaximum:
    var g = initMaxFlowLowerBound[int](2)
    g.add_edge(0, 1, 2, 5)
    doAssert g.max_flow(0, 1).get == 5

  block infeasibleMaximum:
    var g = initMaxFlowLowerBound[int](3)
    g.add_edge(0, 1, 2, 4)
    g.add_edge(1, 2, 0, 1)
    doAssert g.max_flow(0, 2).isNone

  block circulation:
    var g = initMaxFlowLowerBound[int](2)
    g.add_edge(0, 1, 1, 2)
    g.add_edge(1, 0, 0, 2)
    doAssert g.can_flow()

if paramCount() == 1 and paramStr(1) == "--check-flows":
  checkFlows()
else:
  let child = startProcess(getAppFilename(), args = ["--check-flows"], options = {poStdErrToStdOut})
  try:
    let output = child.outputStream.readAll()
    doAssert child.waitForExit() == 0, output
    doAssert output.len == 0, "unexpected library output: " & output
  finally:
    child.close()
