# AtCoder Algorithm Lectures and Library Checker coverage

Reviewed / 確認日: 2026-12-03

[AAL](https://info.atcoder.jp/entry/algorithm_lectures/index) · [2026 history](https://info.atcoder.jp/entry/algorithm_lectures/history_2026) · [Library Checker](https://judge.yosupo.jp/) · [Problem inventory](library_checker_coverage.html)

LC source: [`6a94d97d96c5857de0c4b2a96ff85b49062ce9d3`](https://github.com/yosupo06/library-checker-problems/commit/6a94d97d96c5857de0c4b2a96ff85b49062ce9d3).

This independent source review links to official explanations without reproducing their text, figures or code. Unclassified does not mean missing or failed. Local tests are distinct from online AC.

| Class | Meaning |
|---|---|
| A | Implemented |
| B | Implemented; improve examples |
| C | Partially implemented |
| D | Compose existing parts |
| E | Missing and valuable |
| F | Prefer explanation |

| Lecture / task | Class | Existing module / API | Scope |
|---|---|---|---|
| [Prüfer code](https://info.atcoder.jp/entry/algorithm_lectures/prufer_code) | C | `atcoder/extra/other/random_tree`<br>pruefer_decode / random_tree / enumerate_tree | Decoding and generation exist in the integration base. Separate n=2 termination and O(N) encoding candidates pass their24-profile correctness matrices; formal performance and integration remain pending. |
| [Weighted matching on a path](https://info.atcoder.jp/entry/algorithm_lectures/matching_on_path) | D | `atcoder/extra/math/matrix`<br>Handwritten path DP; max-plus matrices when needed | Unconstrained matching uses a linear DP. The cardinality-constrained O(N log S) learning example is distinct from the lecture’s stronger linear-time and range-query algorithms. |
| [Alien Trick](https://info.atcoder.jp/entry/algorithm_lectures/alien_trick) | F | `atcoder/extra/other/binary_search`<br>minLeft / maxRight | Penalty DP, cardinality tie rules and monotonicity proofs are problem-specific. A [tested learning example](penalty_dp.html) is provided; no extra binary-search wrapper is added. |
| [Monoid design](https://info.atcoder.jp/entry/algorithm_lectures/range_query_monoid_design) | B | `atcoder/extra/monoid/monoid`<br>MonoidOf / GroupOf / ActedMonoidOf | Monoids and actions exist. Explain commutativity, inverses and composition order; isolate the Nim 1.6 compatibility issue. |
| [Vectors, lines, segments and circles](https://info.atcoder.jp/entry/algorithm_lectures/line_segment_circle) | C | `atcoder/extra/geometry/geometry`<br>Point2 / Line2 / Segment2 / Circle2 / dist / intersects | Existing point/shape types and distance routines are present. Ordinary valid line-line and line-segment predicate defects were reproduced; independent fixes are under validation, not integrated. |
| [Dot and cross products](https://info.atcoder.jp/entry/algorithm_lectures/dot_cross_product_2d) | B | `atcoder/extra/geometry/geometry_template`<br>dot / cross | Existing point/vector operations cover these primitives. Explain exact integer versus floating-point arithmetic. |
| [Prime sieve](https://info.atcoder.jp/entry/algorithm_lectures/prime_sieve) | B | `atcoder/extra/math/eratosthenes`<br>initEratosthenes / isPrime / factor / enumPrime | A sieve, primality lookup and factorization are implemented. Explain preprocessing limits and static versus dynamic variants. |
| [Hook-length formula](https://info.atcoder.jp/entry/algorithm_lectures/hook_length_formula) | D | `atcoder/extra/math/combination_table`<br>fact / C | Tree subtree sizes, factorials and inverses can be composed. Young-diagram hooks require a distinct input model. |
| [Todd–Coxeter](https://info.atcoder.jp/entry/algorithm_lectures/todd_coxeter) | E | —<br>— | Coset enumeration is missing. Specify resource limits and termination behavior before implementing it. |
| [String reordering and lexicographic minimization](https://info.atcoder.jp/entry/algorithm_lectures/lex_min_string_concatenation) | F | `atcoder/string`<br>suffix_array / lcp_array / z_algorithm | Most constrained reorderings are problem-specific. Prefer exchange arguments and standard sorting examples. |
| [Linear recurrences and the K-th term](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_kth_term) | B | `atcoder/extra/math/coef_of_generating_function`<br>RationalFormalPowerSeries / // / [] | Rational-series coefficient extraction implements a Bostan–Mori-style algorithm. Matrix and kitamasa are additional existing choices. |
| [Advanced Bostan–Mori](https://info.atcoder.jp/entry/algorithm_lectures/bostan_mori_advanced) | C | `atcoder/extra/math/coef_of_generating_function`<br>(P // Q)[k] | Ordinary coefficient extraction exists; this does not certify every advanced technique in the lecture. |
| [Recovering a recurrence](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_reconstruction) | A | `atcoder/extra/math/berlekamp_massey`<br>berlekampMassey | Field-based Berlekamp–Massey exists, with the finite-prefix contract and regression tests. |
| [Recurrence recovery modulo composite m](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_reconstruction_mod) | E | `atcoder/extra/math/berlekamp_massey`<br>The ordinary field algorithm is insufficient | The ordinary field implementation is insufficient. A dedicated algorithm such as Reeds–Sloane is missing. |
| Dirichlet convolution and inverse (LC / related) | E | —<br>— | Divisor utilities and subset transforms do not implement Dirichlet convolution/inversion with prefix sums. |
| Pfaffian (LC / related) | E | `atcoder/extra/math/matrix`<br>A determinant does not provide the signed Pfaffian | No dedicated implementation in the integration base. An independent pfaffian(matrix) candidate reuses FieldElem and passes24-profile direct tests plus local OJ-format checks; it remains unintegrated. |
| Permutation groups (LC / related) | E | `atcoder/extra/other/itertools`<br>permutations enumerates values; it does not compute group order | Permutation enumeration does not compute a generated group order. A group-order algorithm is missing. |
| Minimum Steiner Tree (LC / related) | E | `atcoder/extra/graph/dijkstra`<br>Shortest paths provide only a building block | Shortest paths are building blocks; terminal-subset DP is missing. A minimum spanning tree is a different problem. |
| Incremental minimum spanning forest (LC / related) | C | `atcoder/extra/structure/link_cut_tree`<br>link / cut / evert | Link-Cut Tree and Kruskal exist, but no integrated edge-replacement API is present. |
| Bivariate FPS (LC / related) | C | `atcoder/extra/math/fft2d`<br>fft2d / multiply2d | Two-dimensional convolution exists. Bivariate inverse, exponential and composition require additional algorithms and precision contracts. |
| [Heavy-Light Decomposition](https://info.atcoder.jp/entry/algorithm_lectures/heavy_light_decomposition) | A | `atcoder/extra/tree/heavy_light_decomposition`<br>initHeavyLightDecomposition / query / lca | Implementation and reference exist. Correct the old table that marked it undetected. |
| [Euler-tour technique](https://info.atcoder.jp/entry/algorithm_lectures/euler_tour_technique) | A | `atcoder/extra/graph/euler_tour`<br>initEulerTour / subtreeRange | Tree flattening exists and differs from an Euler trail through all graph edges. |
| [Linear-time LCA](https://info.atcoder.jp/entry/algorithm_lectures/linear_time_lca) | C | `atcoder/extra/tree/doubling_lowest_common_ancestor`<br>lca | Doubling LCA exists; its preprocessing complexity differs from the lecture target. |
| [Sparse Table](https://info.atcoder.jp/entry/algorithm_lectures/sparse_table) | A | `atcoder/extra/structure/sparse_table`<br>initSparseTable / prod | Implemented for the appropriate idempotent operations. |
| [Disjoint Sparse Table](https://info.atcoder.jp/entry/algorithm_lectures/disjoint_sparse_table) | A | `atcoder/extra/structure/disjoint_sparse_table`<br>initDisjointSparseTable / prod | Implemented; idempotence is unnecessary. |
| [Sqrt Tree](https://info.atcoder.jp/entry/algorithm_lectures/sqrt_tree) | A | `atcoder/extra/structure/sqrt_tree`<br>initSqrtTree / prod | Implementation and documentation exist. |
| [Static range products](https://info.atcoder.jp/entry/algorithm_lectures/static_range_product) | D | `atcoder/extra/structure/disjoint_sparse_table`<br>prod | Use existing disjoint sparse tables where suitable. Do not equate one implementation with all lecture techniques. |
| [Wavelet Matrix](https://info.atcoder.jp/entry/algorithm_lectures/wavelet_matrix_advanced) | B | `atcoder/extra/structure/wavelet_matrix`<br>rank / kth_smallest / range_freq | Existing basic and advanced queries need clearer examples; weighted and two-dimensional contracts differ. |
| [Persistent Segment Tree](https://info.atcoder.jp/entry/algorithm_lectures/persistent_segment_tree) | A | `atcoder/extra/structure/persistent_segment_tree`<br>initialVersion / set / prod | Implemented. Retain the version and ownership contracts. |
| [Chinese remainder theorem](https://info.atcoder.jp/entry/algorithm_lectures/chinese_remainder_theorem) | A | `atcoder/math`<br>crt | The ACL-compatible API and boundary regressions exist. |
| [Primitive roots](https://info.atcoder.jp/entry/algorithm_lectures/primitive_root) | B | `atcoder/internal_math`<br>primitive_root | An internal implementation exists; it is not automatically a stable public API. |
| [Subset zeta/Möbius transforms](https://info.atcoder.jp/entry/algorithm_lectures/subset_zeta_mobius) | C | `atcoder/extra/math/zeta_transform`<br>zeta_subset / movius_subset | Subset/superset APIs exist, but Nim2 import failure and missing movius_subset callback forwarding were reproduced. Fixes remain independent candidates; the integration source is unchanged. |
| [Division-free XOR convolution](https://info.atcoder.jp/entry/algorithm_lectures/division_free_xor_convolution) | C | `atcoder/extra/math/bitwise_convolution`<br>AndConvolution / OrConvolution | AND/OR convolution does not certify division-free XOR over arbitrary coefficient rings. |
| [Convex min-plus convolution](https://info.atcoder.jp/entry/algorithm_lectures/min_plus_convolution) | A | `atcoder/extra/math/min_plus_convolution`<br>minPlusConvolutionConvexArbitrary | The convexity-specific implementation exists; correct the previous undetected status. |
| [Power-sum formulas](https://info.atcoder.jp/entry/algorithm_lectures/faulhaber_formula) | D | `atcoder/extra/math/lagrange_polynomial`<br>lagrange_polynomial | Compose interpolation and modular arithmetic under the degree and field constraints. |
| [Color-Coding](https://info.atcoder.jp/entry/algorithm_lectures/color_coding) | F | —<br>Random sampling plus problem-specific DP | Random coloring alone is a weak abstraction. Explain the problem-specific DP and success probability. |
| [Union-Find complexity](https://info.atcoder.jp/entry/algorithm_lectures/unionfind_complexity) | F | `atcoder/dsu`<br>merge / leader | The DSU exists. Prefer a theory reference rather than another public API. |
| [Basic contest terminology](https://info.atcoder.jp/entry/algorithm_lectures/basic_terms) | F | —<br>— | An explanatory topic, not a missing data structure. |
| [Randomized testing](https://info.atcoder.jp/entry/algorithm_lectures/randomtest) | F | —<br>— | Reuse deterministic seeds, independent oracles and saved counterexamples; a universal testing framework is unnecessary. |
| [Edge coloring complete graphs](https://info.atcoder.jp/entry/algorithm_lectures/complete_graph_edge_coloring) | F | —<br>— | Prefer a small educational construction. Existing bipartite edge coloring solves a different graph class. |
| [Degree sequences](https://info.atcoder.jp/entry/algorithm_lectures/degree_sequence) | E | —<br>— | No dedicated degree-sequence recognition/construction API was identified. Validate against brute-force small graphs before adding one. |
| [Tournaments](https://info.atcoder.jp/entry/algorithm_lectures/tournament) | F | `atcoder/extra/graph/graph_template`<br>Existing building blocks | The representation exists; structural theorems are better taught with examples than hidden behind a generic wrapper. |
| [Modular arithmetic basics](https://info.atcoder.jp/entry/algorithm_lectures/modular_arithmetic) | F | `atcoder/modint`<br>Existing building blocks | The arithmetic exists. Explain congruences and invertibility before introducing more aliases. |
| [Euclidean algorithm](https://info.atcoder.jp/entry/algorithm_lectures/euclidean_algorithm) | F | —<br>— | Use the language standard gcd where sufficient; explain extended identities separately. |
| [Properties of primes](https://info.atcoder.jp/entry/algorithm_lectures/prime) | F | `atcoder/extra/math/eratosthenes`<br>Existing building blocks | Existing sieve and factorization are tools; they do not replace the mathematical explanation. |
| [Polynomials over a prime field](https://info.atcoder.jp/entry/algorithm_lectures/polynomial_over_Fp) | D | `atcoder/extra/math/fps`<br>Existing building blocks | Compose Modint, convolution and FPS operations while checking characteristic and precision bounds. |
| [Bounds involving primes](https://info.atcoder.jp/entry/algorithm_lectures/prime_related_complexity) | F | —<br>— | A mathematical analysis topic rather than another sieve API. |
| [DP optimization by eigenfunctions](https://info.atcoder.jp/entry/algorithm_lectures/eigenfunction) | F | —<br>— | The transition and transform design depend on the problem. Prefer a worked derivation. |
| [Sperner theorem](https://info.atcoder.jp/entry/algorithm_lectures/sperner_theorem) | F | —<br>— | A combinatorial theorem; prioritize explanation and examples. |
| [Transposition principle](https://info.atcoder.jp/entry/algorithm_lectures/transposition_principle) | C | `atcoder/extra/math/power_projection`<br>Existing building blocks | Existing power projection is a related application, not a general automatic transposition engine. |
| [Parking functions](https://info.atcoder.jp/entry/algorithm_lectures/parking_function) | F | `atcoder/extra/math/combination_table`<br>Existing building blocks | Existing arithmetic supports the formulas; the correspondence and proof deserve a guide. |
| [Cycle Lemma](https://info.atcoder.jp/entry/algorithm_lectures/cycle_lemma) | F | —<br>— | Prefer a proof and problem examples over a formula-only wrapper. |
| [Undirected vertex geography](https://info.atcoder.jp/entry/algorithm_lectures/undirected_vertex_geography) | F | `atcoder/extra/graph/gabow_edmonds`<br>Existing building blocks | Matching is an existing building block. Explain the game reduction before proposing a separate API. |
| [Algebra terminology](https://info.atcoder.jp/entry/algorithm_lectures/algebra_terms) | F | `atcoder/extra/monoid/monoid`<br>Existing building blocks | Explain laws independently of the available monoid constructors. |
| [Ackermann and inverse Ackermann](https://info.atcoder.jp/entry/algorithm_lectures/ackermann_function) | F | `atcoder/dsu`<br>Existing building blocks | Prefer complexity explanations; no numerical Ackermann API is needed for ordinary DSU use. |

## Priorities and corrected detection

Reuse HLD, field-based BM, rational-series Bostan–Mori, subset transforms and convex min-plus convolution. Improve discoverability and version compatibility first. Consider Prüfer boundaries, Dirichlet operations, Pfaffians and few-terminal Steiner DP as independent candidates.

## Retained lecture links

- [algebra terms](https://info.atcoder.jp/entry/algorithm_lectures/algebra_terms)
- [degree sequence](https://info.atcoder.jp/entry/algorithm_lectures/degree_sequence)
- [euclidean algorithm](https://info.atcoder.jp/entry/algorithm_lectures/euclidean_algorithm)
- [graph terms](https://info.atcoder.jp/entry/algorithm_lectures/graph_terms)
- [index](https://info.atcoder.jp/entry/algorithm_lectures/index)
- [linearly recurrent sequence](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence)
- [modular arithmetic](https://info.atcoder.jp/entry/algorithm_lectures/modular_arithmetic)
- [polynomial over Fp](https://info.atcoder.jp/entry/algorithm_lectures/polynomial_over_Fp)
- [prime](https://info.atcoder.jp/entry/algorithm_lectures/prime)
- [wavelet matrix basic](https://info.atcoder.jp/entry/algorithm_lectures/wavelet_matrix_basic)
