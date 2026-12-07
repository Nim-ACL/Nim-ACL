# 幾何ライブラリの選び方

## 目的から選ぶ

| 目的 | ライブラリ | 選ぶ条件 |
|---|---|---|
| 点・ベクトル・直線・線分・円 | [Geometry Template](../extra/geometry/geometry_template.html) | dot / cross、距離、交点の基本。 |
| 凸包・多角形 | [Polygon](../extra/geometry/polygon.html) | 向き、境界上、退化入力の仕様を確認。 |
| 最近点対 | [Closest Pair](../extra/geometry/closest_pair.html) | 点数と重複点の条件を確認。 |
| 凸図形の和 | [Minkowski Sum](../extra/geometry/minkowski_sum.html) | 凸性と頂点列の契約を確認。 |

## 前提条件と使い分け

浮動小数点のepsilon比較は厳密な整数幾何と同じ契約ではありません。直線・線分・円で存在しない交点や一致する図形をどう表すかを確認してから使ってください。既存の証明と図は個別ページに保持しています。

## 使用例と詳細仕様

各リンク先の最小例・型指定・計算量を参照してください。

[ライブラリ索引](../index.html)

## 小さな部品から使う / Components

```nim
import std/math
import atcoder/extra/geometry/geometry
let a: Point2[float] = point(0.0, 0.0)
let b = point(3.0, 4.0)
doAssert abs(dist(a,b)-5.0) < 1e-9
doAssert abs(dot(b,b)-25.0) < 1e-9
let edge = segment(a, point(3.0,0.0))
doAssert abs(dist(edge,point(4.0,2.0))-sqrt(5.0)) < 1e-9
let disk: Circle2[float] = circle(a,2.0)
doAssert disk.r == 2.0
```

`geometry`は既存moduleを再exportするfacadeです。狭いimportが必要なら`geometry_template`等を
直接使えます。`dist`は短いfacade名、`distance`は既存名です。同じ意味の別名を新設していません。

この例はfloatの通常の有限値で、距離・点・線分の小部品を使います。全てのgeneric係数型や
退化図形を保証しません。直線の一致・平行・一意な交点を区別し、交点procへ存在しない交点を
要求しないでください。現在の直線間判定に未統合の既知問題があるため、
[個別ページの注意](../extra/geometry/geometry.html#line-predicate)を参照してください。

`tests/documentation/geometry_components.nim`は308件の点と水平直線／線分の距離を独立な解析式と照合します。
