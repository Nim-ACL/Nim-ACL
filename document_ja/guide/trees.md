# 木のアルゴリズムの選び方

## 目的から選ぶ

| 目的 | ライブラリ | 選ぶ条件 |
|---|---|---|
| 最小共通祖先 | [LCA](../extra/tree/doubling_lowest_common_ancestor.html) | doublingの前処理とクエリ。線形時間前処理LCAとは区別。 |
| パスを少数の区間へ分割 | [Heavy-Light Decomposition](../extra/tree/heavy_light_decomposition.html) | 非可換集約では向きを保持する。 |
| 部分木を連続区間へ | [Euler Tour](../extra/graph/euler_tour.html) | 木の平坦化と、全辺を通るEuler路は別の機能。 |
| 全根のDP | [Rerooting](../extra/tree/rerooting.html) | 演算の結合則と辺を渡る処理を分ける。 |

## 前提条件と使い分け

入力が木であること、root、親辺の扱いを個別APIで確認してください。GraphTemplateとStaticGraphでは利用できる型契約が異なることがあります。

## 使用例と詳細仕様

各リンク先の最小例・型指定・計算量を参照してください。

[ライブラリ索引](../index.html)

## 祖先queryの第2引数を区別する

| 既存API | 第2引数 | k本遡る書き方 |
|---|---|---|
| `hld.la(v,k)` | 辺数k | そのまま `hld.la(v,k)` |
| `doubling.ancestor(v,h)` | 根からの絶対深さh | `doubling.ancestor(v,doubling.dep[v]-k)` |

どちらも0<=k<=深さ(v)が必要です。`dist(u,v)`は辺数で、重み和ではありません。
HLDの部分木は `[in_a[v],out_a[v])` の一つの半開区間です。パスは複数区間に分割されるため、
区間構造側の費用も掛かります。[HLDの和の例](../extra/tree/heavy_light_decomposition.html)と
[Doublingの仕様](../extra/tree/doubling_lowest_common_ancestor.html)を参照してください。
向きを持つ非可換なpath foldは、単なる可換和と同じcallbackでは扱いません。

## 辺が変わるグラフと過去の連結性

| 必要な操作 | 選ぶライブラリ | 前提 |
|---|---|---|
| 辺の追加・削除後の連結性を求める | [Offline Dynamic Connectivity](../extra/graph/offline_dynamic_connectivity.html) | 辺が有効な時刻の区間を先に登録する。 |
| 一時的な併合を取り消す | [Rollback DSU](../extra/structure/rollback_dsu.html) | 併合の履歴を保存位置まで巻き戻す。 |
| 併合を時刻順に処理し、過去時点を照会 | [時刻付きDSU](../extra/structure/partially_persistent_dsu.html) | 更新する時刻は非減少。照会は任意の過去時点。 |
| 過去の版から別の併合へ分岐 | [Persistent DSU](../extra/structure/persistent_dsu.html) | merge が新しい版を返す。元の版を保持して比較できる。 |
| 森をオンラインで連結・切断し、木のパスを扱う | [Link-Cut Tree](../extra/structure/link_cut_tree.html) | 森を維持する。サイクルを含むグラフは対象外。 |

次の例は、暫定的に辺を追加して連結性を調べ、保存した状態に戻します。

```nim
import atcoder/extra/structure/rollback_dsu

var uf = initRollbackDSU(3)
discard uf.merge(0, 1)
let snap = uf.snapshot()
discard uf.merge(1, 2)
doAssert uf.same(0, 2)
uf.rollback(snap)
doAssert uf.same(0, 1)
doAssert not uf.same(0, 2)
```
