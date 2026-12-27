const DO_CHECK = true
const DEBUG = false
const DO_TEST = false
include atcoder/extra/header/chaemon_header

solveProc solve(N: int, A: seq[int]):
  echo N
  echo A.join(" ")
  Naive:
    echo A.len
    echo A.join(" ")

when not defined(DO_TEST):
  doAssert solve(2, @[1, 3], output_stdout = false) == "2\n1 3\n"
else:
  discard

when defined(naclStress):
  import atcoder/extra/debug/debug_case
  proc fast(a: seq[int]): string = solve(a.len, a, output_stdout = false)
  proc naive(a: seq[int]): string = solve_naive(a.len, a, output_stdout = false)
  proc generate(rng: var Rand): seq[int] = rng.randomArray(rng.rand(1..8), 0..9)
  debugCase(generate, fast, naive, trials = 20)
# naclStress: DO_TEST
