# 全方位木DP

各頂点を根にした木DPの答えを、全頂点について求めます。次は各頂点から最も遠い頂点までの辺数です。

## 最小例

```nim
import atcoder/extra/tree/rerooting
proc extend(a: int, child: int): int = a + 1
proc merge(a, b: int): int = max(a, b)
var dp = initReRooting[int](4, extend, merge, 0)
dp.add_edge(0, 1)
dp.add_edge(1, 2)
dp.add_edge(2, 3)
dp.solve()
doAssert dp[0] == 3 and dp[1] == 2
doAssert dp[2] == 2 and dp[3] == 3

```

## 推奨API

`initReRooting[T,Weight](N,f,merge,mi,g)`で作ります。fは`f(a,child,weight):T`で子からの情報を加工、mergeは各隣接からの値を結合、miはその単位元、gは`g(merged,vertex):T`で頂点自身を処理します。重みを使わないf(a,child)版、およびgを省略する版もあります。省略したgは`g(a,v)=a`であり、頂点番号を返す関数ではありません。

無重み辺は`add_edge(u,v)`、重み付きは`add_bi_edge(u,v,w)`、向きで重みを変える場合は`add_bi_edge(u,v,w1,w2)`です。重み付きの名前を`addEdge`と説明しません。`solve(root=0)`を実行してから`dp[v]`で答えを取得します。

## 前提・費用

非空・連結・無向の木で、頂点0..N-1を使います。多重辺・自己ループ・閉路は不可。mergeには結合則と単位元が必要です。**現実装ではsuffixを逆順に畳むため、可換なmergeを使ってください。** 任意の非可換Monoidへ対応した実装とは説明しません。f/g/mergeは入力値を破壊せず、必要な中間値は型に収めてください。

callbackをO(1)とすればsolveはO(N)、領域O(N)、結果取得dp[v]はO(deg(v))です。内部は再帰DFSで、深い木のstackに注意してください。辺を変更したらsolveを再実行します。

DPの考え方の参考として[従来の解説リンク](https://algo-logic.info/tree-dp/)を保持します。単なるパス最大長だけなら木の直径、パス集約の更新・照会ならHLDを選べます。

## 既存の検証問題

@{example.rerooting_practice}
