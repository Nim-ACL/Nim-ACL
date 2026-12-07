# 永続DSU

過去の連結状態を残し、別の辺追加へ分岐できます。

## 最小実行例

```nim
import atcoder/extra/structure/persistent_dsu
let original = initPersistentDSU(4)
let one = original.merge(0, 1)
let two = one.merge(1, 2)
doAssert original.leader(0) != original.leader(1)
doAssert one.leader(0) == one.leader(1)
doAssert one.leader(0) != one.leader(2)
doAssert two.size(0) == 3 and one.size(0) == 2
let branch = one.merge(2, 3)
doAssert branch.size(2) == 2 and one.size(2) == 1
```

## 推奨API

`initPersistentDSU(n)`でn個の独立成分を作り、`leader(v)`、`size(v)`を調べます。**merge(a,b)は新しいPersistentDSUを返します**。更新する場合は`d=d.merge(a,b)`、分岐する場合は`let next=d.merge(a,b)`と書きます。通常のDSUの戻り値と同じではありません。sameという公開procはなく、`d.leader(a)==d.leader(b)`で比較します。constructorに型parameterも不要です。

## 前提条件・計算量

n>=0、頂点は0..<n。union by sizeを使い、履歴を壊す経路圧縮はしません。永続配列の参照を木の高さ分行うのでleader/size/mergeはO(log² n)、mergeの追加確保はO(log n)、初期構築はO(n log n)時間/O(n)node。すでに同じ成分ならmergeは元の版を返します。

## 版の保持・使い分け

代入は永続配列のrootを共有するだけで、各版のmerge結果は独立して保持できます。例では同じoneから二つの分岐を作ります。通常のオンライン連結性だけならDSUが軽量です。探索木上の追加/巻き戻しだけならrollback型の構造とも比較してください。

[標準DSU](../../dsu.html)

[辺が変わるグラフと過去の連結性を扱うライブラリの選び方](../../guide/trees.html)
