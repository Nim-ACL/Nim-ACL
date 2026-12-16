# 要素順を保つ結合的な集約

演算子を直接渡すAPIと配列用の補助APIは `atcoder/extra/other/fold_operators` から利用できます。従来の `atcoder/extra/other/fold` は型付きprocと `foldStaircaseSum` を提供します。

`foldAssociative(items, op)` は、`openArray[T]`（`seq[T]` または固定長配列）を入力順のまま結合的な演算で集約し、`T` を返します。演算子または `proc(a, b: T): T` を指定します。既存2引数版に合わせ、空入力は `default(T)` を返します。`foldAssociative(items, op, identity)` では空入力に明示した単位元を返します。単点では演算を呼びません。`fold_associative` は同じ識別子です。

`allProd(items)` は乗算、`allSum(items)` は加算による平衡集約です。空入力では対応する `one(T)` または `zero(T)` を使用し、providerがなければ `ValueError` になります。`allProd(items, identity)`・`allSum(items, identity)` で、行列の次元などに応じて単位元を明示できます。非空入力で単位元は不要です。Segment Treeの `tree.allProd()` は登録演算の全区間結果をO(1)で取得します。

隣り合う区間を各段で左から結合し、余った末尾を次に送ります。5要素は `((A op B) op (C op D)) op E` の順序を保ちます。交換法則は不要です。浮動小数点の丸めにより逐次foldと異なる場合があります。演算の副作用の順序は逐次foldと異なり、参照型要素は参照先を共有します。入力の参照先を維持する場合はその状態を変更しない演算を渡してください。

n要素では演算n−1回、依存の深さO(log n)、入力の作業用コピーと追加領域O(n)です。実時間は中間値サイズによります。次数が近い多項式をNTTで掛ける場合は均衡した段で積の次数が成長します。次数の偏りが大きい場合は隣接区間の合計次数を使う分割も考えられます。中間積を再利用する場合はsubproduct treeを使います。

~~~nim
import atcoder/extra/other/fold_operators

let values = @[2, 3, 5]
doAssert values.allProd() == foldAssociative(values, `*`)
doAssert allSum(values) == 10
doAssert @["A", "B", "C"].foldAssociative(`&`) == "ABC"
doAssert allProd(newSeq[int](), 1) == 1
doAssert foldAssociative(newSeq[string](), `&`, "") == ""
~~~
