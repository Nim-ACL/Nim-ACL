# 順序付き集合・辞書（旧RBST版）

キー順で集合や辞書を保持し、境界検索や順位取得を行う旧実装。

## 型実体化失敗の再現

> **既知の不具合の再現** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。

```nim
import atcoder/extra/structure/set_map_by_randomized_binary_search_tree
var s = initSortedSet[int]()
s.insert(4)
doAssert s.contains(4)
```

## 仕様と使い分け

`initSortedSet`、`initSortedMap` と重複を許すMulti版があります。探索は木の高さに比例する設計です。親リンク修正を含む現行実装では、上の例はNim 1.6.20、2.2.4、2.2.10で動作を確認済みです。列を直接管理する [親参照付き二分木](randomized_binary_search_tree_with_parent.html) の最小例は別に動作確認済みです。

集合・辞書とMulti版は親付きRBSTを使います。探索と順位の取得は木の高さに比例します。独立した番兵を持つインスタンスは個別に初期化してください。代入によるコピーはノードを共有します。位置による分割・結合、集約、遅延更新には [列用RBST](randomized_binary_search_tree_with_parent.html) を使えます。
