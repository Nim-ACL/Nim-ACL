# アドレスを保持するalias

`byaddr(name, typ, expr)`はexprのアドレスを1回取得し、そのpointerを参照するtemplate aliasを宣言します。typに`typeof(nil)`を渡すとpointer型を推論し、明示型なら`ptr typ`を使います。exprはアドレスを取得できるlvalueでなければなりません。

値のコピーや深いcloneはありません。元の変数の再代入後も同じアドレスを指します。seqの再確保・基底objectの移動・破棄・有効期間の終了によりpointerは無効になり得るため、aliasが生きている間は行わないでください。receiverの現在の値を毎回評価するtemplate aliasとは契約が異なります。

`=&`は同moduleの旧構文生成macroですが、一般の式やtupleに対するhygieneまで保証するAPIとして推奨しません。新規コードでは明示的なbyaddrまたは通常のvar引数を選びます。アドレス取得後のアクセスはO(1)です。

## 最小例

```nim
import atcoder/extra/other/reference
var a = @[10, 20, 30]
block:
  byaddr(value, typeof(nil), a[1])
  value += 5
  doAssert a[1] == 25
```
