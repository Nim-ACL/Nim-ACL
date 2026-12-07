# Nim versions and verification scope

This site documents the released v0.5.3.

## Requirements and alternatives

Example compatibility depends on the compiler and configuration. Some examples usable on Nim 2.2 require a workaround on Nim 1.6.20. See each reference for the input and dependency requirements.

<!-- V053_EXECUTION_START -->
## Runnable examples for v0.5.3

Observed with C++, ORC and checks enabled. This table makes no claim about other memory managers. Identical examples in both languages count once. Known failures include library limitations and version/configuration differences. API fragments, unavailable dependencies and missing stdin fixtures are skipped.

| Nim | Execution PASS | Known FAIL | SKIP | Not run |
|---|---:|---:|---:|---:|
| 1.6.20 | 315 | 45 | 26 | 0 |
| 2.2.4 | 349 | 11 | 26 | 0 |
| 2.2.10 | 349 | 11 | 26 | 0 |

### Examples with observed version/configuration differences

- Nim 1.6.20 · [bflow](../extra/graph/bflow.html)、[dijkstra](../extra/graph/dijkstra.html)、[dijkstra_radix_heap](../extra/graph/dijkstra_radix_heap.html)、[dijkstra_result](../extra/graph/dijkstra_result.html)、[graph_template](../extra/graph/graph_template.html)、[chaemon_header](../extra/header/chaemon_header.html)、[factorial](../extra/math/factorial.html)、[formal_power_series_differential_equation](../extra/math/formal_power_series_differential_equation.html)、[modint61](../extra/math/modint61.html)、[multipoint_evaluation_slow](../extra/math/multipoint_evaluation_slow.html)、[newton_method](../extra/math/newton_method.html)、[ntt_quadratic_field](../extra/math/ntt_quadratic_field.html)、[polynomial_taylor_shift](../extra/math/polynomial_taylor_shift.html)、[quadratic_field](../extra/math/quadratic_field.html)、[monoid](../extra/monoid/monoid.html)、[compressed_dual_fenwicktree_2d](../extra/structure/compressed_dual_fenwicktree_2d.html)、[compressed_dual_segtree_2d](../extra/structure/compressed_dual_segtree_2d.html)、[compressed_fenwicktree_2d](../extra/structure/compressed_fenwicktree_2d.html)、[compressed_range_fenwicktree_2d](../extra/structure/compressed_range_fenwicktree_2d.html)、[compressed_segtree_2d](../extra/structure/compressed_segtree_2d.html)、[dense_disjoint_sparse_table_2d](../extra/structure/dense_disjoint_sparse_table_2d.html)、[dense_dual_segtree_2d](../extra/structure/dense_dual_segtree_2d.html)、[dense_segtree_2d](../extra/structure/dense_segtree_2d.html)、[dense_sparse_table_2d](../extra/structure/dense_sparse_table_2d.html)、[link_cut_tree](../extra/structure/link_cut_tree.html)、[monoid_segtree](../extra/structure/monoid_segtree.html)、[offline_rectangle_add_point_get](../extra/structure/offline_rectangle_add_point_get.html)、[offline_rectangle_add_rectangle_sum](../extra/structure/offline_rectangle_add_rectangle_sum.html)、[segtree_2d](../extra/structure/segtree_2d.html)、[sparse_dual_segtree_2d](../extra/structure/sparse_dual_segtree_2d.html)、[sparse_segtree_2d](../extra/structure/sparse_segtree_2d.html)、[splay_tree](../extra/structure/splay_tree.html)
- Nim 2.2.10 · [zeta_transform](../extra/math/zeta_transform.html)
- Nim 2.2.4 · [zeta_transform](../extra/math/zeta_transform.html)
<!-- V053_EXECUTION_END -->
