# ラベル付き木の生成（Prüfer列）

頂点番号が 0 から N−1 の木を辺リストとして作ります。Prüfer列からの復元、乱択、小さい N の全列挙に使えます。

## 最小例

```nim
import atcoder/extra/other/random_tree

doAssert pruefer_decode(@[]) == @[(0, 1)]
doAssert pruefer_decode(@[1, 1]) == @[(0, 1), (2, 1), (1, 3)]

var count = 0
for edges in enumerate_tree(3):
  doAssert edges.len == 2
  inc count
doAssert count == 3
doAssert random_tree(6).len == 5
```

## APIと制約

| API | 入力と結果 |
|---|---|
| `pruefer_decode(code)` | 長さ N−2 の列から N−1 本の辺を復元します。すべての値を 0 以上 N 未満にしてください。空の列は N=2 の木に対応します。 |
| `random_tree(n)` | N≥2。乱数の既定状態を使い、Prüfer列の各位置を一様に選んで木を一つ生成します。 |
| `enumerate_tree(n)` | 現行版では N≥3 で使います。Prüfer列を順に変えて木を一つずつ返します。N=2 は `pruefer_decode(@[])` を一度呼びます。現行iteratorを N=2 で最後まで回すと同じ木が繰り返し出ます。 |

復元は葉の優先度付きキューを使い、時間 O(N log N)、領域 O(N) です。乱択も同じ上界です。全列挙は N≥3 で N^(N−2) 個なので、ごく小さい入力の全探索やテストデータに向きます。頂点数 1 の木が必要なら空の辺リストを使ってください。辺リストから符号化するAPIはこのモジュールにはありません。

[AtCoder Algorithm Lectures: Prüfer Code](https://info.atcoder.jp/entry/algorithm_lectures/prufer_code)

## 頂点数が2のとき

頂点が2個なら、空のPrüfer列を `pruefer_decode` で復元した辺 `(0, 1)` が唯一の木です。
現行の `enumerate_tree(2)` は唯一の木を1回だけ返して終了します。v0.5.3では同じ木を繰り返し返すため、その版では空のPrüfer列を直接復号してください。
`random_tree(2)` は空のPrüfer列を復元して1本の辺を返します。
