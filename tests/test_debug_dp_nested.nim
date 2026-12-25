import atcoder/extra/debug/dp_trace

proc run(tracked: static[bool]): tuple[value: int, order: string] =
  var dp: array[2,array[2,array[2,array[2,int]]]]
  var order = ""
  proc ix(label: char, v: int): int =
    order.add label
    v
  dp[0][0][0][0] = 4
  when tracked:
    when defined(naclTraceDP):
      var trace = initDPTrace(5)
    traceDP(trace, dp):
      dp[ix('a',0)][ix('b',1)][ix('c',0)][ix('d',1)] = dp[ix('e',0)][ix('f',0)][ix('g',0)][ix('h',0)] + 3
      dp[ix('i',1)][ix('j',1)][ix('k',1)][ix('l',1)] += dp[ix('m',0)][ix('n',1)][ix('o',0)][ix('p',1)]
    when defined(naclTraceDP):
      doAssert trace.updates.len == 2
      doAssert trace.updates[0].key == "[0][1][0][1]"
      doAssert trace.updates[1].key == "[1][1][1][1]"
      doAssert trace.updates[1].reads[^1].version == 1
  else:
    dp[ix('a',0)][ix('b',1)][ix('c',0)][ix('d',1)] = dp[ix('e',0)][ix('f',0)][ix('g',0)][ix('h',0)] + 3
    dp[ix('i',1)][ix('j',1)][ix('k',1)][ix('l',1)] += dp[ix('m',0)][ix('n',1)][ix('o',0)][ix('p',1)]
  (dp[1][1][1][1],order)
let expected = run(false)
doAssert expected.value == 7 and expected.order.len == 16
doAssert run(true) == expected
