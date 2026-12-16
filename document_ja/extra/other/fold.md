# 結合的な演算の一括集約

隣り合う値を二分木状にまとめて集約します。積の先頭区間をすべて足す処理にも対応します。

## 最小例

```nim
import atcoder/extra/other/fold
proc add(a, b: int): int = a + b
proc mul(a, b: int): int = a * b
doAssert fold_associative(@[2, 3, 4], mul) == 24
doAssert fold_staircase_sum(@[2, 3, 4], add, mul) == 32
# 2 + 2*3 + 2*3*4
```

## API・代数的条件

`fold_associative(v,f)`は要素の順序を保ち、括弧の付け方を変更します。`f`は結合的である必要があり、交換法則は不要です。通常の左foldと浮動小数点の丸め順序は異なり得ます。

`fold_staircase_sum(v,sum,prod)`は`v[0] + v[0]*v[1] + ...`を分割統治で計算します。積と和の結合則、および積の和への分配則が必要です。順序は入れ替えません。可変長多項式等を均衡した形で合成するときに利用できます。

両方とも空入力は`default(T)`を返します。利用者から単位元・零元を受け取るAPIではないため、それが目的の単位元かを確認してください。callbackで入力の要素を破壊しないでください。参照型の深いcloneは行いません。

要素数nに対するcallback回数はO(n)。`fold_associative`は作業seqにO(n)領域、`fold_staircase_sum`は再帰stackにO(log n)を使います。これはcallbackとTのコピーを単位コストとした計算量です。単純な左foldだけで十分なら標準sequtilsを選べます。

演算子を直接渡す平衡集約と配列用の `allProd`・`allSum` は、[平衡集約の演算子API](fold_operators.html)を参照してください。
