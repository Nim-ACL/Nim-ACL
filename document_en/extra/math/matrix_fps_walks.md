# Count binary words by the number of ones with Matrix[FPS]

Let P0 and P1 count valid words ending in 0 and 1, with x marking each appended 1. For column vectors and rows as destinations, the transition is:

```text
           from 0  from 1
to 0          1       1
to 1          x       0
```

The initial column is (1,0), representing the empty word, and the answer sums the two entries after applying the transition n times. If rows are sources, transpose the transition to [[1,x],[1,0]] and multiply a row state. At length four, direct enumeration of all 16 words gives 1 + 4*x + 3*x².

Work modulo x^13 when only counts through 12 ones are required. Coefficients of higher degree cannot contribute to lower degrees during addition or multiplication. Zero is a stored length-13 zero sequence. One has constant coefficient one; the identity matrix uses that value on its diagonal and zeros off the diagonal. The example calls the existing NTT-capable product and trims each coefficient product to length 13. That small size takes the short-product branch and uses at most 25 temporary coefficients before trimming. Untruncated powers can store degrees proportional to word length.

The linear DP uses O(nD) for the two simple transitions through degree D. Binary matrix power, for dense m by m transition matrices, uses O(log n) matrix squares each with O(m³) coefficient products, plus O(log n) matrix-vector applications with O(m²) products. A coefficient product costs O(D²) for the short loop or O(D log D) with a suitable NTT at larger D. This is useful for very large n with bounded degree; linear DP can be simpler and faster for small n. The complete program examples/math/matrix_fps_walks.nim independently checks both the linear DP and the length-four enumeration. The example depends on the safe matrix-vector power introduced by PR #167.

Read the kth coefficient (0 <= k <= 12) as `(answer[0][k] + answer[1][k])`, where `answer = step.pow(n, initial)`. The public implementation of `pow(A, k, v)` suffices.
