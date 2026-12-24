import std/[options, random]
import atcoder/extra/debug/[stress_test, shrink_case]

proc generate(rng: var Rand): seq[int] = rng.randomArray(12, -3..3, boundaryValues)
proc proper(xs: seq[int]): TestOutcome[int] =
  captureTestOutcome(proc(): int = xs.len)
proc broken(xs: seq[int]): TestOutcome[int] =
  captureTestOutcome(proc(): int =
    for x in xs:
      doAssert x >= 0, "negative"
    xs.len)

let failure = stressTest(generate, broken, proper, seed=20261224).get
doAssert failure.difference == "actual exception AssertionDefect"
doAssert failure.expected.ok and not failure.actual.ok
doAssert failure.actual.message.len > 0
let reduced = shrinkSeq(failure.input, proc(xs: seq[int]): bool =
  let result = broken(xs)
  not result.ok and result.exceptionName == failure.actual.exceptionName,
  simpler=smallerInt)
doAssert reduced.value == @[-1]

let left = captureTestOutcome(proc(): seq[int] = @[1, 2])
let right = captureTestOutcome(proc(): seq[int] = @[1, 3])
doAssert firstDifference(left,right) == "[1]"
let explicitError = captureTestOutcome(proc(): int =
  raise newException(ValueError, "test failure"))
doAssert not explicitError.ok and explicitError.exceptionName == "ValueError"
doAssert firstDifference(explicitError,explicitError) == ""
doAssert firstDifference(explicitError,broken(@[-1])) == "exception type"
echo "structured checked exceptions and counterexample shrinking passed"

let rejectedFirst = shrinkSeq(@[-3], proc(xs: seq[int]): bool =
  xs.len == 1 and xs[0] < 0, simpler=smallerInt)
doAssert rejectedFirst.value == @[-1]
