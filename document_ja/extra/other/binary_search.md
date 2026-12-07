# binary_search

閉区間上で単調な述語が初めて真になる値、または最後に真になる値を求めます。

## 最小実行例

```nim
import atcoder/extra/other/binary_search
proc atLeastThree(x: int): bool = x >= 3
proc atMostThree(x: int): bool = x <= 3
doAssert atLeastThree.minLeft(-10 .. 10) == 3
doAssert atMostThree.maxRight(-10 .. 10) == 3
```

## 前提条件・使い分け

`minLeft` は偽→真、`maxRight` は真→偽を前提にします。探索に使う区間幅と区間外の番兵（下端−1または上端＋1）が `int` に収まるようにしてください。真がない場合は境界外の番兵が返ります。述語評価 O(log(N+1))、追加領域 O(1)。[実数版](binary_search_float.html)
