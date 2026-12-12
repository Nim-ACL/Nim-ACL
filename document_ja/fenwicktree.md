# Fenwick Tree

一点への加算と区間和をO(log N)で処理します。代入ではなく、現在値への加算です。

## 最小例

```nim
import atcoder/fenwicktree
var fw = initFenwickTree[int](5)
fw.add(1, 7)
fw.add(3, -2)
doAssert fw.sum(1 ..< 4) == 5
doAssert fw[3 .. ^1] == -2
doAssert fw[0 ..< 0] == 0
fw.add(^1, 3)
doAssert fw[0 ..< ^0] == 8
```

## 推奨API

`initFenwickTree[T](n)`は長さnの零配列を作ります。`FenwickTreeType(T).init(n)`、`FenwickTree.getType(T).init(n)`も既存の入口です。内部型は符号なし蓄積型もparameterに持つので、利用側で`FenwickTree[int]`と決め打ちせずfactoryから推論してください。既存のfwを零初期化し直す`fw.init(n)`もあります。

| 操作 | 意味 | 費用 |
|---|---|---|
| `fw.add(p,x)` | a[p]へxを加算 | O(log n) |
| `fw.sum(l ..< r)` / `fw[l ..< r]` | 半開区間[l,r)の和 | O(log n) |
| `fw[l .. r]` | 両端を含む和 | O(log n) |
| 構築・再初期化 | n個を0にする | O(n) |

有効な点添字は0..n-1、半開区間は0≤l≤r≤nです。末尾添字`^1`と、半開区間の末端`..< ^0`も使えます。閉区間の`.. ^0`は末尾の次を含むので無効です。空区間の和は0、空の木も作れますが点更新はできません。

整数Tでは内部の対応する符号なし型を使い、和のoverflowは同じbit幅の剰余になります。Modintではその係数型の加減算を用います。一般のMonoidやmin/maxを扱う構造ではありません。nは非負で、O(n)領域を確保できる必要があります。C++ ACLの`sum(l,r)`をそのままNimの呼出形として使わず、Sliceを渡してください。

区間代入・一般の集約はSegment Tree、区間更新も必要ならLazy Segment Tree、範囲の正規化は[rangeutils](rangeutils.html)を参照してください。

## 既存の検証問題

@{example.fenwick_practice}

`init(0)` は既存の木を長さ0に初期化します。
