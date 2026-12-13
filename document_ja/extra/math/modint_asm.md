# 固定・可変法の剰余演算（旧実装）

固定法または可変法で整数の剰余を扱う。固定型の算術に既知の型制約あり。

## 制約の再現

> **既知の不具合の再現** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。 実行時に法を決める場合は [DynamicModInt](../../modint.html) を使えます。

```nim
import atcoder/extra/math/modint_asm

let a = initModInt(-3, 17)
let b = initModInt(5, 17)
doAssert $(a*b) == "2"
```

## 仕様と使い分け

`initModInt` は固定の法、`setMod` は可変の法に使います。剰余演算は固定幅です。可変法の縮約経路はARM系とその他で異なります。下の固定型の積は `ModIntC` が非公開の `v` を見つけられず3版でコンパイルFAILでした。一般用途には [標準Modint](../../modint.html) を使えます。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [標準Modint](../../modint.html)

## ARMの動的剰余

`fastMod` は正の法に対し、ARMで負数を含め `0 ..< m` の剰余を返します。実行確認はApple Siliconです。x86と32-bit ARMは実行未確認です。

```nim
import atcoder/extra/math/modint_asm

when defined(arm) or defined(arm64):
  doAssert fastMod(-36, 17'u32) == 15'u32
```
