discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/mincostflow

block:
  var graph = initMCFGraph[int, int](2)
  let edge = graph.add_edge(0, 1, 1, high(int))
  doAssert graph.flow(0, 1, 1) == (1, high(int))
  doAssert graph.get_edge(edge).flow == 1

block:
  var graph = initMCFGraph[int, int](4)
  const left = high(int) div 2
  graph.add_edge(0, 1, 1, left)
  graph.add_edge(1, 2, 1, high(int) - left)
  doAssert graph.flow(0, 2, 1) == (1, high(int))
  graph.reset()
  doAssert graph.flow(0, 3, 1) == (0, 0)

# Exhaustively assign flows to the three edges, using conservation at vertex 1.
for capA in 0..2:
  for capB in 0..2:
    for capC in 0..2:
      for costA in 0..2:
        for costB in 0..2:
          for costC in 0..2:
            var graph = initMCFGraph[int, int](3)
            graph.add_edge(0, 1, capA, costA)
            graph.add_edge(1, 2, capB, costB)
            graph.add_edge(0, 2, capC, costC)
            var expected = (cap: 0, cost: 0)
            for path in 0..min(capA, capB):
              for direct in 0..capC:
                let flow = path + direct
                let cost = path * (costA + costB) + direct * costC
                if flow > expected.cap or (flow == expected.cap and cost < expected.cost):
                  expected = (flow, cost)
            doAssert graph.flow(0, 2) == expected
