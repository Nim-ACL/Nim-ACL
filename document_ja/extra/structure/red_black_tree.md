# 赤黒木のノード操作

根やノードを直接扱い、位置を指定した挿入・削除・分割・連結を行う。

## 最小例

```nim
import atcoder/extra/structure/red_black_tree

var tree: RedBlackTree[int]
tree.init()
doAssert tree.leaf.color == Color.black
doAssert tree.leaf.cnt == 0
```

## 仕様と使い分け

`init` で番兵を初期化してから `insert`、`erase`、`split`、`join` などを使います。検索キーを渡す順序付き集合とは異なり、位置を表すノード参照を利用します。木の高さに沿って調整を行うため、赤黒木の不変条件と木・ノードの所属を守る必要があります。例で確認したのは初期化と番兵の条件です。木の中順で前後へ移動する補助は [二分木の走査と順位](binary_tree_node_utils.html) を参照してください。
