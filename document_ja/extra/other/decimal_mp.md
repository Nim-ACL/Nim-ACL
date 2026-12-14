# nim-decimalの多倍長初等関数

## nim-decimalを必要とする最小例

既存libmpdec 4.0.1を使用します。適用後のtreeを tools/decimal-mp-binding/identity.txt の2行目と照合してください。

```sh
git clone https://github.com/status-im/nim-decimal.git decimal-binding
git -C decimal-binding checkout --detach d29d8425392167307231f6e0f7834703e0ecaf3b
git -C decimal-binding apply --index "$PWD/tools/decimal-mp-binding/owner.patch"
git -C decimal-binding write-tree
nim c -r --noNimblePath --path:src --path:decimal-binding \
  -d:decimalSystemMpdec -d:naclOwnerObjectEvaluation \
  --passC:-I/opt/homebrew/include --passL:-L/opt/homebrew/lib example.nim
```

```nim
import decimal/[decimal, decimal_lowlevel]
import atcoder/extra/other/decimal_mp
DecimalType.initPrec(30)
let angle = arctan2(newDecimal(0), newDecimal(-1))
doAssert abs(angle - calcPi[DecimalType]()) <= newDecimal("1e-28")
```

## 仕様と使い分け

通常代入は参照共有を維持し、cloneは独立コピーです。互換性が変わるのは旧raw refの型同一性・代入、raw引数・戻り値、コンストラクタproc値、generic制約、内部ポインタスロット、seq[ptr mpd_t]です。型注釈やコンテナにはDecimalTypeを使います。任意の内部スロット書換えに安全な代替はありません。raw借用は所有者の生存中に限定します。反復回数は精度と引数に依存します。Apple Siliconで確認済み。Intel Mac・Linux・Windowsは対象経路未確認。正式性能は未測定です。

```nim
let original: DecimalType = newDecimal("2.5")
let shared: DecimalType = original
let independent = original.clone()
let values: seq[DecimalType] = @[shared, independent]
proc keep(value: DecimalType): DecimalType = value
let make: proc(s: string): DecimalType = newDecimal
proc preserve[T: DecimalType](value: T): T = value
```

固定bindingの所有権管理はApple SiliconのNim 1.6.20、2.2.4、2.2.10でrefc・ORCとも確認済みです。通常代入は参照を共有し、共有ownerが最後の参照までCペイロードを保持します。独立値はcloneで作成します。ORCの反復試験で割当累積はなく、refcのタグ付き追跡では保持されていた先行バッチの割当が後続の回収で解放されました。
