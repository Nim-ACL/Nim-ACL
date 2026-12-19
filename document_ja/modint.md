# Modint

`StaticModInt[M]` と `DynamicModInt[Id]` は、正のmodに対する剰余を格納します。`atcoder/modint` をimportすれば使えます。

## コンストラクタ

符号付き・符号なし整数は `Mint.init(value)` でmodを取って構築します。`var x: Mint` の初期値は0です。同じModint型の値も `init` に渡せます。`char` や `bool` は明示的に整数へ変換してください。

```nim
import atcoder/modint

type Mint = modint998244353
var total = Mint.init(0)
for x in [1, -2, 5]: total += x
doAssert total.val == 4
doAssert Mint.init(-1).val == 998244352
doAssert Mint.mod == 998244353
```

組込み型は `modint998244353`、`modint1000000007`、`modint`（`DynamicModInt[-1]`）です。これらにはNimの `int` からの暗黙変換もあります。独自の型でも `Mint.init` はconverterの宣言なしで使えます。暗黙変換が必要なら既存の `useStaticModInt(Name, M)` / `useDynamicModInt(Name, Id)` で型と `int` converterを宣言できます。

## set_mod

動的modは `Mint.setMod(m)` で設定します。計算量はO(1)、ACLとの共通契約は `1 <= m <= 2_000_001_000` です。値を構築する前に設定し、mod変更前の値を再利用しないでください。異なる `Id` の状態は独立です。静的modにはACLの範囲内の正のコンパイル時整数を指定します。

```nim
import atcoder/modint

type Mint = DynamicModInt[0]
Mint.setMod(11)
let x = Mint.init(10)
doAssert (x * 1234).val == 9
doAssert Mint.getMod.int == 11
```

## mod

`Mint.mod` はmodをNimの `int` で返します。`getMod` も利用でき、返却型は静的modでは `int`、動的modでは `uint32` です。

## val

`x.val` は `0 ..< Mint.mod` の剰余を `int` で返します。`$x` はその値を文字列にします。いずれもO(1)です。

## 各種演算

単項 `-`、二項 `+`、`-`、`*`、`/`、`==` / `!=`、代入演算 `+=`、`-=`、`*=`、`/=` が使えます。整数を左右のどちらに置くこともできます。増減は `inc` / `dec`（既存の別名 `++` / `--` も可）で行います。C++の後置インクリメント構文はありません。

`a / b` は `gcd(b.val, Mint.mod) == 1` が前提です。合成数modでも可逆な要素の除算は使えますが、Modint全体が体になるとは限りません。除算はO(log mod)、その他の算術はO(1)です。

```nim
import atcoder/modint

type Mint = modint998244353
var x = Mint.init(3)
x += 2
x *= 4
x -= 1
x /= 19
doAssert x == 1
x.inc
x.dec
doAssert (2 + x).val == 3
doAssert (-x + x).val == 0
doAssert Mint.init(3).pow(5).val == 243
doAssert Mint.init(3).inv() * 3 == 1
doAssert Mint.init(0).pow(0) == 1
```

## pow

`x.pow(k)`（または `x ^ k`）は非負整数 `k` に対しO(log k)です。`0^0` は1をmodで取った値です。既存のNim拡張では、`x` が可逆で `-k` が表現可能なら負の指数も使えます。ACLとの共通契約は非負指数です。

## inv

`x.inv()` は `gcd(x.val, Mint.mod) == 1` が前提で、O(log mod)です。現実装は非可逆な入力をすべて検出するわけではありません。前提外の入力で値が返っても逆元を保証しません。

## raw

整数変数からは `Mint.raw(x.uint32)` でmodを取らずに構築します。現実装では、変数が `uint32` でなければこの明示変換が必要です。`0 <= x < Mint.mod` は呼出側の責任であり検査しません。剰余であることが分からない値には `init` を使ってください。

```nim
import atcoder/modint

type Mint = modint1000000007
var sum = Mint.init(0)
for i in 0 ..< 100: sum += Mint.raw(i.uint32)
doAssert sum.val == 4950
```

## Tips（別のmod・複数のmod）

```nim
import atcoder/modint

type Other = StaticModInt[1000000009]
type A = DynamicModInt[0]
type B = DynamicModInt[1]
A.setMod(11)
B.setMod(13)
doAssert A.init(12).val == 1
doAssert B.init(12).val == 12
doAssert Other.init(1000000010).val == 1
```

算術の共通契約は [ACL Modint](https://atcoder.github.io/ac-library/production/document_ja/modint.html) に対応します。構築方法、整数変換、`getMod` の型はNim実装に従います。

## estimateRational

static・dynamic Modintの値を小さな合同分数として表示するには `x.estimateRational(ub)` を使います。分母が正で `ub` 以下（既定値は `int(sqrt(modulus))`）の既約分数を対象にし、法 `m` に対して各分母の分子を `(-m/2, m/2]` に取ります。`(abs(分子) + 分母, 分子, 分母)` が辞書順で最小の候補を返します。`ub >= 1` とし、中間整数が表現可能な範囲で使用してください。元の分数を特定するには、その分数が候補の中で一意になる範囲条件が別途必要です。

```nim
import atcoder/modint

type Mint = modint998244353
let x = Mint.init(-2) / Mint.init(3)
doAssert x.estimateRational(10) == "-2/3"
```

## @{keyword.examples}

@{example.modint_usage}

### 静的素数法の逆元の実装

Linux x86-64のGCC構成では、法998244353と1000000007の静的ModIntに固定指数のFermat法を使います。法は型から確定し、実行時に素数判定を行いません。公開する `inv` と除算の契約は同じです。この2法の零元に対する従来の返り値0も維持します。その他の構成、他の法、動的ModIntは既存の拡張Euclid経路を使用します。
