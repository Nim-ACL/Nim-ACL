# Minimum-cost assignment with the Hungarian algorithm

Assign N different jobs to N people, one per person, minimizing the total cost. The previous page incorrectly described maximization.

## Minimal example

```nim
import atcoder/extra/graph/hungarian
let costs = @[@[4,1,3], @[2,0,5], @[3,2,2]]
let (minimumCost, job) = hungarian(costs)
doAssert minimumCost == 5
var sum = 0
var seen = newSeq[bool](costs.len)
for person in 0..<costs.len:
  doAssert job[person] >= 0 and job[person] < costs.len
  doAssert not seen[job[person]]
  seen[job[person]] = true
  sum += costs[person][job[person]]
doAssert sum == minimumCost
```

## Recommended API and output

`hungarian(costs)`, also written `costs.hungarian()`, returns (minimum cost,assignment sequence). job[i] is the job assigned to person i. The result is also compared with an independent permutation oracle. Tie-breaking between optimal assignments is unspecified.

For maximization, negate the costs, minimize, then negate the returned total. Avoid negating the minimum integer and prevent overflow in intermediate values and totals. This does not introduce a new mode or alias.

## Preconditions and coefficient type

The supported input described here is a **nonempty square matrix of finite int costs**. Rows must have equal length. All costs, reduced costs, potentials and sums must fit int. Negative costs are allowed. The implementation tracks whether a reduced cost has been seen, so a finite cost equal to the old integer sentinel is accepted.

Although the declaration has a generic T parameter, some potential/work arrays are fixed to int. That declaration alone does not establish general float or arbitrary-precision support.

An empty matrix is outside this contract because the routine reads A[0]. Rectangular matrices are also outside the recommended contract: unused columns can reach a negative index during assignment reconstruction. Use problem-appropriate dummy rows/columns to obtain a square instance, or model the required assignment count with [MinCostFlow](../../mincostflow.html). Replacing forbidden edges with a large constant does not automatically detect infeasibility.

## Complexity, alternatives and verification

For square input, time is O(N³) and auxiliary space O(N), excluding the O(N²) input matrix. The input is unchanged. The old 10^8 size statement was not a practical guarantee for this cubic-time/dense-input algorithm.

Use [Hopcroft–Karp](hopcroft_karp.html) for unweighted cardinality matching, or MinCostFlow for flow constraints and incomplete assignment. The existing [Library Checker Assignment Problem](https://judge.yosupo.jp/problem/assignment) adapter is `src/verify/extra/graph/yosupo_assignment_problem_test.nim`.

The example and 145 small square instances, including negative costs and ties, are compared against independent permutation enumeration on Nim 1.6.20/2.2.4/2.2.10. These are local tests, not new online acceptance or rectangular-input support.

## Finite costs near the integer boundary

The search maintains the minimum reduced cost seen for each unvisited column. A cost enters the minimum on the first visit, even when it exceeds `high(int) div 2`. The minimum over these columns determines the next potential update. This preserves the usual tight-edge augmentation and costs O(n³) time and O(n) auxiliary space.

For H = high(int) div 2, the matrix `@[@[0, 0], @[H+1, H+1]]` has minimum cost H+1. All intermediate values in this example fit in `int`. The original initialization could report H because the artificial slack capped an update. The normal residual-cost arithmetic still requires representable intermediate values, including negation of the final potential.
