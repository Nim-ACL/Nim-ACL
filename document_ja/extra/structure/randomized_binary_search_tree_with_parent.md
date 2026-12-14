# 親参照付きランダム化二分木

列を順序のまま木に格納し、位置やノードで分割・連結する。

## 列の構築を確認した最小例

```nim
import atcoder/extra/structure/randomized_binary_search_tree_with_parent

var tree = initRandomizedBinarySearchTree[int]()
tree.build(@[3, 1, 4])
doAssert tree.len == 3
doAssert tree.to_vec(tree.root) == @[3, 1, 4]
```

## 仕様と使い分け

`initRandomizedBinarySearchTree` で初期化し、`build` で列を構築します。`split` と `merge` はランダム化された木の経路をたどり、釣り合いの期待値に基づき期待O(log n)です。型指定によって部分木の集約や遅延作用を追加します。ノードや木を分割前のsnapshotとして再利用する用途には向きません。キー順の集合・辞書とは区別し、[順序付き容器の参照](set_map_by_randomized_binary_search_tree.html)も確認してください。

ノード指定の分割では、分割後の両方の木に親リンクを対応させます。結合後の根には親がありません。入力の木が所有するノードを渡してください。

親付きRBSTと順序集合ラッパーで同一の二分木ユーティリティモジュールを参照します。両モジュールを同時にimportしても、既存型を維持し、同一generic overloadの多重定義を避けます。両import順で確認しました。
