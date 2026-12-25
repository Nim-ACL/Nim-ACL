import atcoder/extra/debug/dp_trace

var dp = [4, 0, 0, 0]
when defined(naclTraceDP):
  import std/json
  import atcoder/extra/debug/execution_trace
  var trace = initDPTrace()
traceDP(trace, dp):
  dp[1] = dp[0]
  dp[2] = dp[1]
dp[0] = 9
invalidateDP(trace)
traceDP(trace, dp):
  dp[3] = dp[0]
doAssert dp == [9, 4, 4, 9]
when defined(naclTraceDP):
  let execution = exportExecution(trace)
  doAssert execution.events[0].dependencies.len == 0
  doAssert execution.events[1].dependencies == @[1]
  doAssert execution.events[2].dependencies.len == 0
  execution.saveExecution("read_observations.json")
  let events = parseFile("read_observations.json")["events"]
  for i, version in [0, 1, -1]:
    doAssert events[i]["reads"][0]["version"].getInt == version
  doAssert events[0]["reads"][0]["value"].getStr == "4"
  doAssert events[2]["reads"][0]["value"].getStr == "9"
