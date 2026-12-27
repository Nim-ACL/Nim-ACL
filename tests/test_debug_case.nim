when defined(naclStress):
  import std/[json, os]
  import atcoder/extra/debug/debug_case

  type Input = tuple[n:int, xs:seq[int], text:string]
  proc gen(rng:var Rand):Input = (3,@[4,2,3],"abc")
  proc valid(x:Input):bool = x.n==x.xs.len and x.n>0 and x.text.len>0
  proc refSolve(x:Input):int =
    for v in x.xs: result+=v
  proc fast(x:Input):int = refSolve(x)+1
  proc shrink(x:Input):seq[Input] =
    if x.n>1:result.add (x.n-1,x.xs[0..<x.n-1],x.text)
    for candidate in smallerCases(x):result.add candidate
  debugCase(gen,fast,refSolve,valid=valid,simpler=shrink,trials=1)
  if getEnv("NACL_STRESS_REPLAY").len == 0:
    let report=parseFile("stress-report.json")
    doAssert report["status"].getStr=="failure"
    doAssert report["minimized"]["input"]["n"].getInt==1
    doAssert report["minimized"]["input"]["xs"].len==1
    doAssert report["minimized"]["input"]["text"].getStr.len==1
    doAssert report["shrink"]["accepted"].getInt>0
    let selected=shrinkInput(@[low(int),2],proc(x:seq[int]):bool=x.len>0,
      maxAttempts=30)
    doAssert selected.value == @[0]
    echo "debugCase constrained tuple / integer sequence PASS"
else:
  import atcoder/extra/debug/debug_case
  static: doAssert not compiles(debugCase(1, 2, 3))
  echo "debugCase disabled PASS"
