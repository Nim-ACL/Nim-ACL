import std/[unittest, random, math]
import atcoder/extra/heuristic/[budget, sampling]

suite "cooperative budgets":
  test "zero, one and endpoint iteration semantics":
    var empty = initIterationBudget(0)
    check not empty.nextStep()
    check empty.steps == 0
    var single = initIterationBudget(1)
    check single.nextStep()
    check single.progress == 0.0
    check not single.nextStep()
    var b = initIterationBudget(3)
    for expected in [0.0, 0.5, 1.0]:
      check b.nextStep()
      check b.progress == expected
    check b.steps == 3
    check not b.nextStep()

  test "explicit stop and invalid settings":
    var b = initIterationBudget(5)
    b.stop()
    check not b.nextStep()
    expect ValueError:
      discard initIterationBudget(-1)
    expect ValueError:
      discard initTimeBudget(10, reserveMs = 11)
    expect ValueError:
      discard initTimeBudget(10, checkEvery = 0)

  test "zero usable time does not consume a step":
    var b = initTimeBudget(10, reserveMs = 10)
    check not b.nextStep()
    check b.steps == 0
    check b.stopped

suite "explicit RNG and weighted choice":
  test "fixed seeds reproduce same sequence and endpoints excluded":
    var a = initRand(73)
    var b = initRand(73)
    for i in 0 ..< 10000:
      let x = uniform01(a)
      check x == uniform01(b)
      check x >= 0.0 and x < 1.0

  test "zero weights never selected, huge weights do not overflow":
    var rng = initRand(3)
    for i in 0 ..< 1000:
      check chooseWeighted(rng, [0.0, 1.0, 0.0]) == 1
      let k = chooseWeighted(rng, [1e308, 0.0, 1e308])
      check k == 0 or k == 2

  test "invalid weights rejected":
    var rng = initRand(7)
    expect ValueError:
      discard chooseWeighted(rng, [0.0, 0.0])
    expect ValueError:
      discard chooseWeighted(rng, [-1.0, 1.0])
    expect ValueError:
      discard chooseWeighted(rng, [NaN, 1.0])
    expect ValueError:
      discard chooseWeighted(rng, [Inf, 1.0])
