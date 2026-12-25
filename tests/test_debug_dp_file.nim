import atcoder/extra/debug/dp_trace
when defined(naclTraceDP):
  import std/[json, os]
var dp = [1,0,0]
traceDPFile(dp):
  for i in 1..2:
    dp[i] = dp[i-1] + 1
  let answer = dp[2]
doAssert answer == 3
when defined(naclTraceDP):
  let payload = parseFile("dp.trace.json")
  doAssert payload["events"].len == 2
  removeFile("dp.trace.json")
