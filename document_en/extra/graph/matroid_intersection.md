# Unweighted matroid intersection

Supply two predicates that accept the indicator array of an independent set on the same ground set. Each predicate must define a matroid and must accept the empty set. `maximumCommonIndependentSet` returns a maximum-cardinality common independent set as sorted indices. The predicates answer only the given set; they must not retain the indicator array.

Each iteration performs BFS on the exchange graph without allocating its edges. Starting vertices can be added in the first matroid and terminal vertices can be added in the second. The shortest exchange path increases the common set by one. When no path exists, the matroid intersection augmenting-path theorem gives maximal cardinality. Auxiliary space is O(n) and the number of oracle calls is O((r+1)n²) for result rank r. The cost of evaluating each predicate is separate.

For the exchange rule and its proof, see [MIT matroid intersection notes](https://math.mit.edu/~goemans/18453S17/matroid-intersect-notes.pdf). The conditions of [ABC399 G](https://atcoder.jp/contests/abc399/editorial/12569) motivate the partition and graphic matroid example; solving its interval-query version may require faster updates.
