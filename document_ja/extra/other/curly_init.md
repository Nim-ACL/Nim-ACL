# initへの波括弧構文

型に対する`t{a,b,...}`を`t.init(a,b,...)`へ展開します。型が対応するinitを提供している必要があります。Nim標準のobject構築子や集合literalとは別です。

macroはASTを文字列化して再parseします。複雑な型式・名前解決・他の`{}`overloadがある場合まで万能なconstructorとして扱わず、通常の`Type.init(...)`を基本にしてください。引数のコピー・所有権・実行時費用は選択されたinitの契約に従います。この構文自体に独立した状態やcontainerはありません。

## 最小例

```nim
import atcoder/extra/other/curly_init
type Box = object
  value: int
proc init(_: typedesc[Box], x: int): Box = Box(value: x)
let b = Box{7}
doAssert b.value == 7
```
