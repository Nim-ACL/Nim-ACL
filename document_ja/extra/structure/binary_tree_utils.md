# 順序付き二分木の検索補助

順序付き集合・辞書の木に対して境界検索や順位アクセスを行う。

## 制約の再現

> **既知の不具合の再現** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。

```nim
import atcoder/extra/structure/[binary_tree_utils, set_map_by_randomized_binary_search_tree]

var s = initSortedSet[int]()
s.incl 4
s.incl 9
doAssert s.contains(4)
doAssert not s.contains(7)
doAssert s.getKey(s.lower_bound(7)) == 9
```

## 仕様と使い分け

`lower_bound`、`upper_bound`、`contains`、`kth_element` などを対応する木に適用します。探索コストは木の高さ、または木が提供するsplay操作に依存します。木の構造や比較規則は利用するバックエンドが提供します。下の旧RBST集合と組み合わせた対照は3版とも型の実体化で失敗しました。単に自作ノードの前後へ移動する場合は [二分木の走査と順位](binary_tree_node_utils.html) を参照してください。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [順序付き集合](sorted_set_map.html)
