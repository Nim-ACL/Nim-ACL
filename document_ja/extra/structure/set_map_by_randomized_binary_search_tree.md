# 順序付き集合・辞書（旧RBST版）

キー順で集合や辞書を保持し、境界検索や順位取得を行う旧実装。

## 型実体化失敗の再現

> **既知の不具合の再現** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。

```nim
import atcoder/extra/structure/set_map_by_randomized_binary_search_tree
var s = initSortedSet[int]()
s.incl 4
doAssert s.contains(4)
```

## 仕様と使い分け

`initSortedSet`、`initSortedMap` と重複を許すMulti版があります。探索は木の高さに比例する設計です。現行コンパイラの3版では、下の初期化がRBST型の実体化で失敗しました。列を直接管理する [親参照付き二分木](randomized_binary_search_tree_with_parent.html) の最小例は別に動作確認済みです。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [順序付き集合](sorted_set_map.html)
