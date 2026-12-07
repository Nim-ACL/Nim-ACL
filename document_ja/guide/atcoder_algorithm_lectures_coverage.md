# AtCoder Algorithm Lectures・Library Checker 対応表

Reviewed / 確認日: 2026-12-03

[AAL](https://info.atcoder.jp/entry/algorithm_lectures/index) · [2026 history](https://info.atcoder.jp/entry/algorithm_lectures/history_2026) · [Library Checker](https://judge.yosupo.jp/) · [Problem inventory](library_checker_coverage.html)

LC source: [`6a94d97d96c5857de0c4b2a96ff85b49062ce9d3`](https://github.com/yosupo06/library-checker-problems/commit/6a94d97d96c5857de0c4b2a96ff85b49062ce9d3).

公式の本文・図・コードを転載せず、既存実装との対応を独自に評価しています。未分類を未実装やFAILとみなしません。ローカル試験とオンラインACは区別します。

| 区分 | 意味 |
|---|---|
| A | 十分に実装済み |
| B | 実装済み、説明・例を補強 |
| C | 部分的に実装済み |
| D | 既存部品の組合せで対応 |
| E | 未実装、追加価値あり |
| F | APIより解説を優先 |

| 講座・課題 | 区分 | 既存module・API | 対応範囲 |
|---|---|---|---|
| [Prüfer code](https://info.atcoder.jp/entry/algorithm_lectures/prufer_code) | C | `atcoder/extra/other/random_tree`<br>pruefer_decode / random_tree / enumerate_tree | 本体は復号・生成を実装済み。n=2終端修正とO(N)符号化を独立候補へ保存し、24構成の正当性を確認。正式性能・統合は未完了。 P1: 候補の採否、API例と境界契約 |
| [パス上の重み付きマッチング](https://info.atcoder.jp/entry/algorithm_lectures/matching_on_path) | D | `atcoder/extra/math/matrix`<br>通常のパスDPは手書き＋必要ならmax-plus行列 | 制約なしは線形DPで対応。個数制約のO(N log S)学習例を追加。講座のより強い線形時間・区間クエリ実装とは区別する。 P1: 解説、個数制約版は独立候補 |
| [Alien Trick](https://info.atcoder.jp/entry/algorithm_lectures/alien_trick) | F | `atcoder/extra/other/binary_search`<br>minLeft / maxRight | ペナルティ付きDP、個数の同点規則、単調性の証明は問題依存。[動く学習例](penalty_dp.html)を追加。binary searchラッパーは増やさない。 P1: callbackと捕捉なし版の使い分け |
| [区間クエリのためのモノイド設計](https://info.atcoder.jp/entry/algorithm_lectures/range_query_monoid_design) | B | `atcoder/extra/monoid/monoid`<br>MonoidOf / GroupOf / ActedMonoidOf | モノイド・作用は実装済み。可換性・逆元・合成順序の説明とNim1.6互換性の切り分けを優先。 P0: 契約と使い分け |
| [平面ベクトル・直線・線分・円](https://info.atcoder.jp/entry/algorithm_lectures/line_segment_circle) | C | `atcoder/extra/geometry/geometry`<br>Point2 / Line2 / Segment2 / Circle2 / dist / intersects | 点・図形の型や距離等は既存。直線間と直線–線分の判定で通常の有効入力の不具合を確認し、独立候補で修正を検証中。統合本体は未修正。 P0: 既存幾何facadeの利用例 |
| [平面ベクトルの内積と外積](https://info.atcoder.jp/entry/algorithm_lectures/dot_cross_product_2d) | B | `atcoder/extra/geometry/geometry_template`<br>dot / cross | 点・ベクトル実装あり。整数と浮動小数点の使い分けを説明する。 P1: 学習ガイド |
| [素数篩](https://info.atcoder.jp/entry/algorithm_lectures/prime_sieve) | B | `atcoder/extra/math/eratosthenes`<br>initEratosthenes / isPrime / factor / enumPrime | 素数篩と素因数テーブルによる分解が実装済み。static版との使い分けを説明する。 P0: 上限と領域のガイド |
| [フック長の公式](https://info.atcoder.jp/entry/algorithm_lectures/hook_length_formula) | D | `atcoder/extra/math/combination_table`<br>fact / C | 根付き木の部分木サイズと階乗・逆元で木の線形拡張を数えられる。Young図形のhook構成などは入力モデルに依存。 P2: 定理を説明するサンプル |
| [Todd–Coxeter法](https://info.atcoder.jp/entry/algorithm_lectures/todd_coxeter) | E | —<br>— | 剰余類列挙は未実装。任意の有限群列挙は組合せ爆発し、停止と資源上限の契約が必要。 P3: 仕様・検証器から設計 |
| [文字列の並べ替えと辞書順最小化](https://info.atcoder.jp/entry/algorithm_lectures/lex_min_string_concatenation) | F | `atcoder/string`<br>suffix_array / lcp_array / z_algorithm | 一般の並べ替えは問題固有。連結文字列の順序比較などは解説と標準sortの例を優先する。 P1: 交換法則の学習例 |
| [線形漸化的数列・第K項](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_kth_term) | B | `atcoder/extra/math/coef_of_generating_function`<br>RationalFormalPowerSeries / // / [] | 有理型母関数の係数抽出はBostan–Mori型。kitamasaとMatrixも既存。未検出という旧表を修正する。 P0: 係数順序と最小例 |
| [Bostan–Mori（発展）](https://info.atcoder.jp/entry/algorithm_lectures/bostan_mori_advanced) | C | `atcoder/extra/math/coef_of_generating_function`<br>(P // Q)[k] | 通常の係数抽出を実装済み。講座の全発展的応用まで同一APIが保証するわけではない。 P1: 通常版と発展範囲の区別 |
| [線形漸化式の復元](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_reconstruction) | A | `atcoder/extra/math/berlekamp_massey`<br>berlekampMassey | 体上の最短漸化式復元を実装済み。有限prefixに関する契約と回帰が存在する。 P1: 係数抽出への接続例 |
| [線形漸化式の復元（mod m）](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_reconstruction_mod) | E | `atcoder/extra/math/berlekamp_massey`<br>通常の体版では代替不可 | 合成数mod用のReeds–Sloane等は未実装。既存BMの分母を非可逆にしてはいけない。 P2: 専用アルゴリズムとoracle |
| Dirichlet Convolution / Inverse (LC / related) | E | —<br>— | 約数・素因数・集合変換はあるが、Dirichlet畳み込みとprefix sumsの専用機能は未実装。 P1: 小さいNの素朴oracleから |
| Pfaffian (LC / related) | E | `atcoder/extra/math/matrix`<br>行列式では一般に符号付き平方根を代替できない | 統合本体に専用実装なし。FieldElemを再利用する独立候補pfaffian(matrix)を保存。有限体・標数2・浮動小数点の24構成とローカルOJ形式を確認。未統合。 P1: C++ Expander・独立レビュー・正式性能 |
| 置換群 (LC / related) | E | `atcoder/extra/other/itertools`<br>permutationsは列挙であり群の位数計算ではない | Schreier–Sims等による群の位数計算は未実装。順列列挙との誤検出を避ける。 P2: LC対照可能な候補 |
| Minimum Steiner Tree (LC / related) | E | `atcoder/extra/graph/dijkstra`<br>最短路は部分部品 | 端点数に指数的なsubset DP等の専用処理は未実装。MSTとは異なる。 P1: 少数terminalのDP候補 |
| Incremental Minimum Spanning Forest (LC / related) | C | `atcoder/extra/structure/link_cut_tree`<br>link / cut / evert | Link-Cut TreeとKruskalはあるが、辺追加に対する最大辺置換の統合APIは未実装。 P2: LCT契約と辺IDの回帰から |
| Bivariate FPS (LC / related) | C | `atcoder/extra/math/fft2d`<br>fft2d / multiply2d | 二次元畳み込みはあるが、二変数FPSの逆数・指数・合成等は未実装。 P2: 精度形状と係数環を先に決める |
| [重軽分解（HLD）](https://info.atcoder.jp/entry/algorithm_lectures/heavy_light_decomposition) | A | `atcoder/extra/tree/heavy_light_decomposition`<br>initHeavyLightDecomposition / query / lca | 実装・個別docsあり。旧表の未検出を訂正。 既存APIを利用 |
| [オイラーツアーテクニック](https://info.atcoder.jp/entry/algorithm_lectures/euler_tour_technique) | A | `atcoder/extra/graph/euler_tour`<br>initEulerTour / subtreeRange | 木の平坦化が実装済み。Euler路とは区別。 既存APIを利用 |
| [線形時間LCA](https://info.atcoder.jp/entry/algorithm_lectures/linear_time_lca) | C | `atcoder/extra/tree/doubling_lowest_common_ancestor`<br>lca | doubling版あり。線形前処理LCAとは異なる計算量。 P2: 必要性と頻度を先に確認 |
| [スパーステーブル](https://info.atcoder.jp/entry/algorithm_lectures/sparse_table) | A | `atcoder/extra/structure/sparse_table`<br>initSparseTable / prod | 実装・docs・冪等演算の回帰あり。 既存APIを利用 |
| [Disjoint Sparse Table](https://info.atcoder.jp/entry/algorithm_lectures/disjoint_sparse_table) | A | `atcoder/extra/structure/disjoint_sparse_table`<br>initDisjointSparseTable / prod | 実装済み。冪等性不要。 既存APIを利用 |
| [Sqrt Tree](https://info.atcoder.jp/entry/algorithm_lectures/sqrt_tree) | A | `atcoder/extra/structure/sqrt_tree`<br>initSqrtTree / prod | 実装と説明あり。 既存APIを利用 |
| [静的な列の区間積](https://info.atcoder.jp/entry/algorithm_lectures/static_range_product) | D | `atcoder/extra/structure/disjoint_sparse_table`<br>prod | 結合則だけでDSTを選べる。講座中の全手法を一つの実装と同一視しない。 使い分けガイド |
| [Wavelet Matrix（基礎・発展）](https://info.atcoder.jp/entry/algorithm_lectures/wavelet_matrix_advanced) | B | `atcoder/extra/structure/wavelet_matrix`<br>rank / kth_smallest / range_freq | 実装済み。weighted / 2D等の対応範囲を個別ページで区別。 P1: 問い合わせ別の例 |
| [永続セグメント木](https://info.atcoder.jp/entry/algorithm_lectures/persistent_segment_tree) | A | `atcoder/extra/structure/persistent_segment_tree`<br>initialVersion / set / prod | 実装済み。versionとコピーの契約を保持。 既存APIを利用 |
| [中国剰余定理](https://info.atcoder.jp/entry/algorithm_lectures/chinese_remainder_theorem) | A | `atcoder/math`<br>crt | ACL互換APIと境界回帰あり。 既存APIを利用 |
| [原始根](https://info.atcoder.jp/entry/algorithm_lectures/primitive_root) | B | `atcoder/internal_math`<br>primitive_root | 実装は内部API。公開された安定APIと同一視しない。 P2: public化の必要性を確認 |
| [ゼータ・メビウス変換](https://info.atcoder.jp/entry/algorithm_lectures/subset_zeta_mobius) | C | `atcoder/extra/math/zeta_transform`<br>zeta_subset / movius_subset | subset/supersetの既存APIはあるが、Nim2のimport失敗とmovius_subsetのcallback未転送を確認。修正は独立候補で、統合本体は未修正。 P0: 既存有効入力の不具合修正と3版互換性 |
| [XOR畳み込み（除算なし）](https://info.atcoder.jp/entry/algorithm_lectures/division_free_xor_convolution) | C | `atcoder/extra/math/bitwise_convolution`<br>AndConvolution / OrConvolution | AND/OR版と一般のFFTだけでは除算なしXORを保証しない。 P2: 対応係数環の仕様から |
| [凸数列のmin-plus畳み込み](https://info.atcoder.jp/entry/algorithm_lectures/min_plus_convolution) | A | `atcoder/extra/math/min_plus_convolution`<br>minPlusConvolutionConvexArbitrary | 凸性を前提とする既存APIを確認。旧未検出を訂正。 既存APIを利用 |
| [べき乗和の公式](https://info.atcoder.jp/entry/algorithm_lectures/faulhaber_formula) | D | `atcoder/extra/math/lagrange_polynomial`<br>lagrange_polynomial | 補間とmodintの組合せで対応可能。素数modと次数条件を確認。 学習サンプル |
| [Color-Coding](https://info.atcoder.jp/entry/algorithm_lectures/color_coding) | F | —<br>乱択＋問題固有DP | 色の割当だけのラッパーは利点が小さい。DP設計と成功確率を説明する。 P2: 学習ガイド |
| [Union-Findの計算量上界](https://info.atcoder.jp/entry/algorithm_lectures/unionfind_complexity) | F | `atcoder/dsu`<br>merge / leader | 実装はある。講座の理論はAPI追加より解説を優先。 公式解説への案内 |
| [競技プログラミング基本用語集](https://info.atcoder.jp/entry/algorithm_lectures/basic_terms) | F | —<br>— | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [ランダムテストによるデバッグ](https://info.atcoder.jp/entry/algorithm_lectures/randomtest) | F | —<br>— | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [完全グラフの辺彩色数](https://info.atcoder.jp/entry/algorithm_lectures/complete_graph_edge_coloring) | F | —<br>— | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [単純無向グラフの次数列](https://info.atcoder.jp/entry/algorithm_lectures/degree_sequence) | E | —<br>— | 対応範囲と追加価値を独立に検証する。 P2: 説明と小さい対照を優先 |
| [トーナメント](https://info.atcoder.jp/entry/algorithm_lectures/tournament) | F | `atcoder/extra/graph/graph_template`<br>既存部品 / existing building blocks | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [合同式の基礎](https://info.atcoder.jp/entry/algorithm_lectures/modular_arithmetic) | F | `atcoder/modint`<br>既存部品 / existing building blocks | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [Euclidの互除法](https://info.atcoder.jp/entry/algorithm_lectures/euclidean_algorithm) | F | —<br>— | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [素数の性質](https://info.atcoder.jp/entry/algorithm_lectures/prime) | F | `atcoder/extra/math/eratosthenes`<br>既存部品 / existing building blocks | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [素数を法とする多項式](https://info.atcoder.jp/entry/algorithm_lectures/polynomial_over_Fp) | D | `atcoder/extra/math/fps`<br>既存部品 / existing building blocks | 対応範囲と追加価値を独立に検証する。 P2: 説明と小さい対照を優先 |
| [素数に関する評価](https://info.atcoder.jp/entry/algorithm_lectures/prime_related_complexity) | F | —<br>— | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [固有関数によるdp高速化](https://info.atcoder.jp/entry/algorithm_lectures/eigenfunction) | F | —<br>— | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [Spernerの定理](https://info.atcoder.jp/entry/algorithm_lectures/sperner_theorem) | F | —<br>— | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [転置原理入門](https://info.atcoder.jp/entry/algorithm_lectures/transposition_principle) | C | `atcoder/extra/math/power_projection`<br>既存部品 / existing building blocks | 対応範囲と追加価値を独立に検証する。 P2: 説明と小さい対照を優先 |
| [Parking Function](https://info.atcoder.jp/entry/algorithm_lectures/parking_function) | F | `atcoder/extra/math/combination_table`<br>既存部品 / existing building blocks | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [Cycle Lemma](https://info.atcoder.jp/entry/algorithm_lectures/cycle_lemma) | F | —<br>— | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [未訪問頂点へ進むグラフゲーム](https://info.atcoder.jp/entry/algorithm_lectures/undirected_vertex_geography) | F | `atcoder/extra/graph/gabow_edmonds`<br>既存部品 / existing building blocks | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [代数構造用語集](https://info.atcoder.jp/entry/algorithm_lectures/algebra_terms) | F | `atcoder/extra/monoid/monoid`<br>既存部品 / existing building blocks | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |
| [アッカーマン関数・逆関数](https://info.atcoder.jp/entry/algorithm_lectures/ackermann_function) | F | `atcoder/dsu`<br>既存部品 / existing building blocks | 専用APIの追加より、講座と既存部品の使い方を確認する。 P2: 説明と小さい対照を優先 |

## 優先順位と誤検出の訂正

HLD、体上のBM、有理型母関数のBostan–Mori型処理、集合変換、凸min-plusを再利用します。先に既存APIの説明とバージョン互換性を改善し、Prüfer境界、Dirichlet、Pfaffian、少数terminal Steinerを独立候補として検討します。

## 既存の講座リンク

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
