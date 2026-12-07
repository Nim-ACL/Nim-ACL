# 大きな整数の素因数分解

固定基底のMiller–Rabinによる素数判定と、Pollardのrho法による正の整数の素因数分解を行います。小さい上限内の多数の問い合わせには、[エラトステネス法](eratosthenes.html)を優先してください。

## 最小実行例

この実装は128ビット乗算にC++の `__int128` を使うため、対応するC++ backendでコンパイルします。

```nim
import atcoder/extra/math/factorization
let n = 360
let factors = factor(n)
var recovered = 1
for (prime, exponent) in factors:
  doAssert prime >= 2 and isPrime(prime) and exponent > 0
  for j in 0..<exponent: recovered *= prime
doAssert recovered == n
doAssert factor(1).len == 0
doAssert isPrime(2) and not isPrime(4)
let small = 1
doAssert not (small >= 2 and isPrime(small))
```

## 推奨API・入力範囲

`factor(n: int): seq[(int,int)]` は `(素因数,正の指数)` の列です。n=1は空列です。0・負の整数の素因数分解は対象にせず、呼出し側でn>=1を確認します。内部でTableを使うため、出力の並び順には依存しません。昇順表示が必要なら返り値をsortしてください。

`isPrime(n:int):bool` は素数判定です。**現行実装はisPrime(1)をtrueにする不具合が残っています。** 呼出し側で `n >= 2 and isPrime(n)` と判定してください。上例のfactor(1)は専用の早期returnがあるため、この不具合とは区別します。本体修正は今回統合していません。

## 型・overflowと実装上の注意

対象はintで、任意精度型のgeneric APIではありません。素数判定の基底はn<=10^9で4個、それ以上で12個です。rhoの更新にはmod乗算後の加算と `y-x+n` があるため、それらもintへ収めます。非負の中間値を保つ十分条件として、素因数分解では `1 <= n <= int.high div 2` を使い、さらに実行時間・メモリを満たす入力に限定します。

C++拡張型への依存を、通常のCやJSで使えるという説明へ広げません。Nim-ACLの別のC向けModint候補が、このmodule固有のC++依存も解消したという意味ではありません。

## 計算量と使い分け

固定個数の基底を使う素数判定はO(log n)回のmod乗算です。rho法の費用は因数・反復数に依存します。この実装はcを1から試す決定的なループであり、固定時間や高速化率、厳密な最悪時上界を公開契約として保証していません。分解結果の再帰とTableも使います。

小さい整数を繰り返し分解するなら篩で最小素因数を前計算し、試し割りで間に合う入力には[約数・整数utility](divisor.html)等を選びます。大きな素数・半素数の速度は対象入力で別に検証してください。

## 検証と残課題

最小例はNim 1.6.20/2.2.4/2.2.10のC++/refc/checkedで実行します。isPrime(1)の失敗する独立probeは成功例と別に保存し、修正済みと扱いません。これらは全int域の素数判定証明や、全因数分解入力の実行時間認証ではありません。
