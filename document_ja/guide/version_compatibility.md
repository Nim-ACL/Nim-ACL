# Nimバージョンと検証範囲

このサイトは公開済みv0.5.3の仕様を扱います。

## 前提条件・使い分け

文書の例は版・構成に依存します。新しいNimで動作した例が全てNim 1.6.20でも動くとは限りません。例の制約と外部依存は個別ページを参照してください。

<!-- V053_EXECUTION_START -->
## v0.5.3の使用例検証

C++・ORC・checked構成の結果です。ほかのメモリ管理方式について、この表を根拠に同じ結果とは判定しません。日英で同一のコードは1例として数えます。既知FAILには本体の問題と版・構成依存を含み、API断片や外部依存・入力未指定はSKIPです。

| Nim | 実行PASS | 既知FAIL | SKIP | 未検証 |
|---|---:|---:|---:|---:|
| 1.6.20 | 315 | 45 | 26 | 0 |
| 2.2.4 | 349 | 11 | 26 | 0 |
| 2.2.10 | 349 | 11 | 26 | 0 |

### 版・構成による差が確認された例

- Nim 1.6.20 · [bflow](../extra/graph/bflow.html)、[dijkstra](../extra/graph/dijkstra.html)、[dijkstra_radix_heap](../extra/graph/dijkstra_radix_heap.html)、[dijkstra_result](../extra/graph/dijkstra_result.html)、[graph_template](../extra/graph/graph_template.html)、[chaemon_header](../extra/header/chaemon_header.html)、[factorial](../extra/math/factorial.html)、[formal_power_series_differential_equation](../extra/math/formal_power_series_differential_equation.html)、[modint61](../extra/math/modint61.html)、[multipoint_evaluation_slow](../extra/math/multipoint_evaluation_slow.html)、[newton_method](../extra/math/newton_method.html)、[ntt_quadratic_field](../extra/math/ntt_quadratic_field.html)、[polynomial_taylor_shift](../extra/math/polynomial_taylor_shift.html)、[quadratic_field](../extra/math/quadratic_field.html)、[monoid](../extra/monoid/monoid.html)、[compressed_dual_fenwicktree_2d](../extra/structure/compressed_dual_fenwicktree_2d.html)、[compressed_dual_segtree_2d](../extra/structure/compressed_dual_segtree_2d.html)、[compressed_fenwicktree_2d](../extra/structure/compressed_fenwicktree_2d.html)、[compressed_range_fenwicktree_2d](../extra/structure/compressed_range_fenwicktree_2d.html)、[compressed_segtree_2d](../extra/structure/compressed_segtree_2d.html)、[dense_disjoint_sparse_table_2d](../extra/structure/dense_disjoint_sparse_table_2d.html)、[dense_dual_segtree_2d](../extra/structure/dense_dual_segtree_2d.html)、[dense_segtree_2d](../extra/structure/dense_segtree_2d.html)、[dense_sparse_table_2d](../extra/structure/dense_sparse_table_2d.html)、[link_cut_tree](../extra/structure/link_cut_tree.html)、[monoid_segtree](../extra/structure/monoid_segtree.html)、[offline_rectangle_add_point_get](../extra/structure/offline_rectangle_add_point_get.html)、[offline_rectangle_add_rectangle_sum](../extra/structure/offline_rectangle_add_rectangle_sum.html)、[segtree_2d](../extra/structure/segtree_2d.html)、[sparse_dual_segtree_2d](../extra/structure/sparse_dual_segtree_2d.html)、[sparse_segtree_2d](../extra/structure/sparse_segtree_2d.html)、[splay_tree](../extra/structure/splay_tree.html)
- Nim 2.2.10 · [zeta_transform](../extra/math/zeta_transform.html)
- Nim 2.2.4 · [zeta_transform](../extra/math/zeta_transform.html)
<!-- V053_EXECUTION_END -->
