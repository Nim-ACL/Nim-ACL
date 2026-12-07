# 一般グラフ最大マッチング（Gabow–Edmonds）

無向グラフから端点を共有しない辺を最大個数選びます。奇閉路を含むため二部グラフにならない場合にも使えます。

## 最小例

```nim
import atcoder/extra/graph/gabow_edmonds

var g = initGabowEdmonds(5)
for (u, v) in [(0, 1), (1, 2), (2, 0), (2, 3), (3, 4)]:
  g.add_edge(u, v)
doAssert g.maxMatching().len == 2
```

## APIと使い分け

`initGabowEdmonds(n)` で初期化し、番号が `0 ..< n` の異なる頂点を `add_edge(u, v)` で結びます。最後に `maxMatching()` を一度呼び、得られた頂点対の列を使います。対の順序や、複数ある最適解のどれが返るかに依存しないでください。辺を追加して求め直す場合は新しいグラフを作ります。

隣接辺とマッチ・探索状態に O(V+E) の領域を使います。時間は頂点からの増加路探索と、奇閉路のラベル更新に依存します。確実に二部グラフなら [Hopcroft–Karp](hopcroft_karp.html) を選ぶと、左右の頂点を明示でき、最小頂点被覆も取得できます。

[Library Checker: General Matching](https://judge.yosupo.jp/problem/general_matching)
