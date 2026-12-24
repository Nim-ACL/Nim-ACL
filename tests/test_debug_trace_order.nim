import atcoder/extra/debug/dp_trace

proc evaluate(tracked: static[bool]): tuple[data: array[2,array[2,int]], order:seq[string]] =
  var dp = [[1,2],[3,4]]
  var order:seq[string]
  proc ix(name:string, v:int):int =
    order.add name
    v
  proc rhs(v:int):int =
    order.add "rhs"
    v
  template chmax(x,y:untyped) =
    if x < y: x = y
  proc chmin(x:var int,y:int) =
    order.add "chmin"
    if x > y: x = y
  template operations() =
    dp[ix("row1",0)][ix("col1",1)] = rhs(dp[ix("readrow",1)][ix("readcol",0)])
    dp[ix("row2",1)][ix("col2",1)] += rhs(2)
    chmax(dp[ix("row3",0)][ix("col3",0)],rhs(dp[1][1]))
    chmin(dp[ix("row4",0)][ix("col4",1)],rhs(1))
  when tracked:
    when defined(naclTraceDP):
      var log = initDPTrace(20)
    traceDP(log,dp):
      dp[ix("row1",0)][ix("col1",1)] = rhs(dp[ix("readrow",1)][ix("readcol",0)])
      dp[ix("row2",1)][ix("col2",1)] += rhs(2)
      chmax(dp[ix("row3",0)][ix("col3",0)],rhs(dp[1][1]))
      chmin(dp[ix("row4",0)][ix("col4",1)],rhs(1))
    when defined(naclTraceDP):
      doAssert log.updates.len == 3 and log.omitted == 1
      doAssert log.updates[^1].previous == -1
  else:
    operations()
  (dp,order)
let plain = evaluate(false)
let traced = evaluate(true)
echo plain, "\n", traced
doAssert plain == traced
