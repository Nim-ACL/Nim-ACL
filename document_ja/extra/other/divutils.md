# 整数の床・天井除算

負の被除数・除数も含め、商を負の無限大または正の無限大へ丸めます。Nimの通常の`div`は0方向への切捨てなので、負数では結果が異なります。

## 最小例

```nim
import atcoder/extra/other/divutils
doAssert (-7 /. 3) == -3
doAssert (-7 /^ 3) == -2
doAssert (-7 %. 3) == 2
doAssert (-7 %^ 3) == -1
doAssert ceilDiv(7, -3) == -2
doAssert ceilMod(7, -3) == 1
```

## API・前提条件

| API | 意味 |
|---|---|
| `ceilDiv(a,b)` / `a /^ b` | 天井商 |
| `ceilMod(a,b)` / `a %^ b` | `a = ceilDiv(a,b)*b + ceilMod(a,b)`の余り |
| `a /. b` / `a %. b` | 標準`floorDiv` / `floorMod`への入口 |

引数は同じ整数型で、`b != 0`が必要です。天井余りは0、または除数と逆符号です。符号付き最小値を-1で割る商は表せず、`ceilDiv`は明示的に`OverflowDefect`を送出します。その組合せの`ceilMod`は0です。

符号なしの天井商は利用できますが、非零の天井余りは負になるため、`ceilMod`は`RangeDefect`を送出します。床演算は標準mathの契約に従います。演算自体はO(1)時間・領域です。例の恒等式を呼出側で検証する際も、中間の商×除数の表現可能性に注意してください。

整数の個数や周期の丸めに使います。実数の丸めは標準`ceil` / `floor`、単調な境界探索は`binary_search`を選びます。
