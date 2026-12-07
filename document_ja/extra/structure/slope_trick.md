# Slope Trick

凸な区分線形関数を、折れ点の追加・最小値取得・区間内最小化で更新します。

## 最小実行例

```nim
import atcoder/extra/structure/slope_trick
var cost = initSlopeTrick[int64]()
for a in [1'i64, 4, 9]: cost.add_abs(a)
let best = cost.query()
doAssert best.min_f == 8 and best.lx == 4 and best.rx == 4
cost.shift(2, 5)
cost.add_all(3)
doAssert cost.query().min_f == 11
doAssert cost.query().lx == 6 and cost.query().rx == 9
var evaluation = cost
doAssert evaluation.get(6) == 11
doAssert cost.len == 6 # get consumes evaluation's breakpoints, not cost's.
```

## 推奨APIと関数の意味

`initSlopeTrick[int64]()`はf(x)=0から始めます。`add_abs(a)`で|x-a|、`add_a_minus_x(a)`でmax(a-x,0)、`add_x_minus_a(a)`でmax(x-a,0)、`add_all(c)`で定数cを加えます。queryの返すQueryにはmin_fと、最小値を取る区間の端lx/rxがあります。非有界な端は±(T.high div 3)という有限のsentinelで表すので、真の±無限大との通常の数値演算には使いません。

`shift(a)`はf_new(x)=f_old(x-a)。`shift(a,b)`はa<=bを要求し、f_new(x)=min{f_old(y): x-b<=y<=x-a}です。`clear_right()`はy<=xでの最小化、`clear_left()`はy>=xでの最小化を行います。名前を逆に解釈しないでください。

## 破壊的な操作・コピー

**get(x)は折れ点を全て消費します。** 単なる読取りではありません。例のように`var evaluation=cost`へ値コピーしてから呼べば、元のcostを保持できます。コピーは保持する折れ点数に比例します。

`left.merge(right)`は二つの関数の和をleftへ作り、rightのheapを消費します。内部では小さい側から併合するため、必要なら左右をswapします。rightが元の関数を保持するとは扱わず、同じobjectや重なるaliasを両引数へ渡してはいけません。公開push_L/pop_L等は内部表現を直接扱う低水準操作で、任意に組み合わせると不変条件を破ります。

## 前提条件・計算量

このconstructorはT.highと整数除算divを使います。例では符号付きint64を使い、任意のfloatや係数環に対応すると仮定しません。座標・累積shiftはsentinelから十分離し、符号反転・減算・費用合計を含む全演算がTに収まる入力にします。

現在の折れ点数をMとすると、query/add_all/shift/lenはO(1)、hinge/absの追加はO(log(M+1))。getやclearはheapから実際にpopするので、消費するk個にO(k log(M+1))かかります。mergeは小さい側のk個を移し、O(k log(M+k+1))。記憶領域はO(M)です。lenはデータ列の長さでなくL/Rの折れ点の合計です。

## 応用・使い分け・検証

移動可能範囲に応じたmin更新と、絶対値費用の追加を繰り返す凸DPに向きます。直線の最小値集合を扱うConvex Hull TrickやLi Chao Treeとは操作が異なります。任意の重みの傾き操作は[Generalized Slope Trick](generalized_slope_trick.html)の条件も比較してください。

最小例と小さな整数格子での素朴DP比較をNim 1.6.20/2.2.4/2.2.10で実行しました。既存の併合回帰は`tests/test_extra_slope_trick_merge.nim`です。大きな値の安全性や任意の問題固有遷移を保証するものではありません。
