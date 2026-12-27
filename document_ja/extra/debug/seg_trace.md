# Segment Tree の操作可視化

`atcoder/extra/debug/seg_trace` を追加し、構築済みの通常Segment Treeを `traceSegFile(tree)` で囲むと、点更新・区間取得・全体取得・境界探索を観測できます。

```nim
import atcoder/segtree
import atcoder/extra/debug/seg_trace

proc op(a,b:int):int = a+b
proc e():int = 0
var tree = initSegTree[int](@[1,2,3,4],op,e)
traceSegFile(tree):
  tree[1] = 5
  echo tree.prod(0..<4)
  echo tree.max_right(0,proc(x:int):bool = x <= 6)
```

`-d:naclTraceDS` または `-d:naclTraceAll` で有効化します。定義なしでは観測処理はコンパイルから除去されます。標準出力は通常の結果で、別途 seg.trace.json を実行ディレクトリに生成します。既存の tools/local_trace/viewer.py でHTMLへ変換できます。

```sh
python3 tools/local_trace/viewer.py seg.trace.json -o seg.html
```

ノード番号、実際に読み書きされた値、半開区間、左・右の畳み込みオペランド、境界探索の実際の述語結果を記録します。初期値は既存の物理配列から最大128ノードを読み、残りは欠測と明記します。標準4000イベントの上限があり、欠測した値は補いません。観測のためにop、e、検索述語を追加実行しません。組込みのスカラーと単純なtupleを表示し、任意の型の独自formatterは呼び出しません。

構築後の安定したストレージを持つ1個の木を対象とし、同じスコープ内での再初期化・移動は対象外です。複数の木は別々のログ名を使用します。異なる実装の比較には論理チェックポイントを使用し、木形状や物理観測値の相違だけで数学的誤りと判定しません。
