# 固定・可変法の剰余演算（旧実装）

固定法または可変法で整数の剰余を扱う。

## 制約の再現

以下は固定型修正後に動作する例です。
```nim
import atcoder/extra/math/modint_asm

let a = initModInt(-3, 17)
let b = initModInt(5, 17)
doAssert $(a*b) == "2"
```

## 仕様と使い分け

`initModInt` は固定の法、`setMod` は可変の法に使います。剰余演算は固定幅です。可変法の縮約経路はARM系とその他で異なります。固定型の算術は同じ型の剰余を扱います。固定型の文字列化は正規化済みの十進剰余を返します。動的型の表示には従来の型とNimの解決規則が適用されます。一般用途には [標準Modint](../../modint.html) を使えます。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [標準Modint](../../modint.html)

## ARMの動的剰余

`fastMod` は正の法に対し、ARMで負数を含め `0 ..< m` の剰余を返します。実行確認はApple Siliconです。x86と32-bit ARMは実行未確認です。

```nim
import atcoder/extra/math/modint_asm

when defined(arm) or defined(arm64):
  doAssert fastMod(-36, 17'u32) == 15'u32
```
