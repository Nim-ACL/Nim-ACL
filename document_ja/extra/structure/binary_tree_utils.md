# 順序付き二分木の検索補助

順序付き集合・辞書の木に対して境界検索や順位アクセスを行う。

## 制約の再現

> **v0.5.3 の履歴** 旧RBSTラッパーと組み合わせた例は Nim 1.6.20／2.2.4／2.2.10 で失敗しました。現行の掲載例は `sorted_set_map` を使い、この3版で動作を確認しています。

```nim
import atcoder/extra/structure/[binary_tree_utils, sorted_set_map]

var orderedValues = initSortedSet[int]()
discard orderedValues.insert(4)
discard orderedValues.insert(9)
doAssert orderedValues.contains(4)
doAssert not orderedValues.contains(7)
doAssert orderedValues.getKey(orderedValues.lower_bound(7)) == 9
```

## 仕様と使い分け

`lower_bound`、`upper_bound`、`contains`、`kth_element` などを対応する木に適用します。探索コストは木の高さ、または木が提供するsplay操作に依存します。木の構造や比較規則は利用するバックエンドが提供します。旧RBSTラッパーには独自のAPIがあり、以前の例で使っていた `incl` は提供されません。単に自作ノードの前後へ移動する場合は [二分木の走査と順位](binary_tree_node_utils.html) を参照してください。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [順序付き集合](sorted_set_map.html)
