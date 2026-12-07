# 小規模グラフの彩色数

隣接頂点を異なる色にするための色数を、独立集合の部分集合DPと剰余判定で調べます。辺彩色や、各頂点に付ける色そのものの復元ではありません。

## 最小実行例

```nim
import atcoder/extra/graph/chromatic_number
let triangle = @[@[false,true,true], @[true,false,true], @[true,true,false]]
doAssert chromatic_number(triangle) == 3
let path = @[@[false,true,false], @[true,false,true], @[false,true,false]]
doAssert chromatic_number(path) == 2
doAssert chromatic_number(newSeq[seq[bool]]()) == 0
```

## APIと入力

`chromatic_number(g: seq[seq[bool]]): int` は色数を返します。N×Nの対称な隣接行列を使い、対角はfalseにします。重み・多重辺数は入力しません。空グラフの返り値は0です。入力は変更しません。

部分集合ごとの独立集合数を求め、1色、2色、…と色数を増やして判定します。計算には三つの**固定した法** 10^9+7、10^9+11、10^9+21を使います。乱数seedを使う関数ではありません。

## 判定の限界と整数境界

剰余の非零判定を使うため、非零の数がすべての法で0になる場合を一般に排除する証明は、このAPIの契約には含めません。整数演算が正しく収まる条件では、非零を検出した色数で彩色できると判定しますが、零への衝突は必要色数を過大に見積もる可能性があります。小さい全数試験のPASSを、全入力の厳密保証へ広げないでください。

`2^N` の長さ・独立集合数・剰余積・各判定の加算総和がintへ収まる必要があります。64ビットint上のN<=20程度を実用上の目安とし、より大きなNを型幅だけで許容しません。型幅32ビットや任意の巨大グラフへの対応を意味しません。

## 計算量と使い分け

三つの法を定数と数え、時間O(N·2^N)、入力を除く領域O(2^N)です。N=20で二つのint配列だけでも約16MiBを使います。最小色数だけのAPIで、色の割当列は返しません。

[乱択独立集合探索](maximum_independent_set.html)は別のヒューリスティックであり、この彩色数DPの正確な独立集合数計算の代用にはなりません。二部判定だけが必要なら二色の通常探索を使う方が簡潔です。

## 検証・関連問題

0〜5頂点の単純無向グラフ全1100個について、色の割当を直接バックトラックする独立oracleと照合します。最小例と合わせ、Nim 1.6.20/2.2.4/2.2.10のC++/refc/checkedを確認します。

[Library Checker Chromatic Number](https://judge.yosupo.jp/problem/chromatic_number)は厳密な色数を求める課題です。既存moduleの存在、小規模oracle、公式形式のrunner、オンラインACはそれぞれ別の状態として扱います。
