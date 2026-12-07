# 線分の交点で分割するグラフ

線分の端点と交点を頂点にして、同じ線分上の隣り合う頂点を結ぶ。

## 最小例

```nim
import std/algorithm

import atcoder/extra/geometry/[geometry_template, segment_graph]

let a = initSegment(initPoint(0.0, 0.0), initPoint(2.0, 0.0))
let b = initSegment(initPoint(1.0, -1.0), initPoint(1.0, 1.0))
let (vertices, adj) = segment_arrangement(@[a, b])
doAssert vertices.len == 5 and adj.len == 5
var degree4 = 0
for neighbors in adj:
  if neighbors.len == 4: inc degree4
doAssert degree4 == 1
```

## 仕様と使い分け

`segment_arrangement` は点列と隣接リストを返します。n本から候補点を列挙し、重複削除後の点数をvとすると、ソート前の候補数kに対して O(n²+k log k+nv) です。交点を追加する段階では平行な線分の組を飛ばします。重なる共線線分をまとめたい場合は `merge_segments` を先に検討してください。点の比較は浮動小数点誤差の影響を受けます。単一の線分対の判定には [幾何テンプレート](geometry_template.html) を使います。
