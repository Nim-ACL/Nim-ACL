# Sliding Window Aggregation（SWAG）

列の末尾追加・先頭削除と、順序を保った全体の集約を行います。

## 最小実行例

```nim
import atcoder/extra/structure/sliding_window_aggregation
proc combine(a, b: string): string = a & b
proc identity(): string = ""
var window = initSlidingWindowAggregation[string](combine, identity)
doAssert window.empty and window.fold_all == ""
for word in ["a", "b", "c"]: window.push(word)
doAssert window.len == 3 and window.fold_all == "abc"
window.pop()
window.push("d")
doAssert window.fold_all == "bcd"
for i in 0 ..< 3: window.pop()
doAssert window.empty and window.fold_all == ""
```

## 推奨API

`initSlidingWindowAggregation[T](op, e)`、`push(x)`、`pop()`、`fold_all()`、`len`、`empty`を使います。popは先頭を取り除き、値は返しません。空のfold_allはe()を返します。

## 条件・計算量

opは結合的、eは両側の単位元である必要があります。可換性は不要で、例は文字列の順序も確認します。pushは償却O(1)、popは償却O(1)/最悪O(n)、fold_all/len/emptyはO(1)。これは1回のop/eとTのコピーをO(1)とした計算量で、文字列連結の費用は別です。空のpopは呼ばないでください。空constructorを使わず、op/eを必ず設定します。

## 所有権・使い分け

2本のstackに値と部分集約を保持します。T内のrefを外から変更すると、保存した集約と値が食い違う可能性があります。独立したdeep snapshotを作る機能ではありません。窓の端だけを動かすならSWAG、任意の一点更新・区間集約にはSegment Treeを選びます。std/dequesだけでは集約値を維持しません。

[区間クエリの選び方](../../guide/range_queries.html)
