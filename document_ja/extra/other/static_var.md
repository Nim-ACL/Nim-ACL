# 型ごとの共有変数

型ごとに1つのglobal変数を作り、その格納先へアクセスします。

## 最小実行例

```nim
import atcoder/extra/other/static_var
staticVar SomeInteger:
  visits: int
int$.visits = 7
int32$.visits = 3
doAssert int$.visits == 7
doAssert int32$.visits == 3
doAssert get_global_addr_of_visits(int)[] == 7
```

## 推奨API

`staticVar TypeClass:`内にname: Typeを宣言します。`T$.name`は生成したgetterの参照先、`get_global_addr_of_name(T)`はそのptrです。型パラメータUを使う例では `name: U.type` のようにも宣言できます。

## 前提条件・注意

object instanceごとのfieldでもself省略でもありません。同じ実体型を使う全呼出しで状態を共有し、型aliasなら別の格納先とは限りません。thread-localや同期機能はありません。getter名は通常のexported名として生成するため、衝突を避けるfield名・scopeを選びます。

## 計算量・使い分け

アクセスはO(1)、具体化された型・fieldごとに1個の格納先です。macroはテキストをparseStmtする方式で、任意の名前解決に対するhygieneを保証しません。状態管理でinstanceごとに独立した値が必要なら通常のobject fieldを使います。

[既存APIの使用例](../../guide/api_examples.html) · [バージョンの検証範囲](../../guide/version_compatibility.html)
