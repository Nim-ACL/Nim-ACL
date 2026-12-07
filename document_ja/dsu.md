# DSU（素集合データ構造）

集合の併合、連結判定、成分サイズの取得を行います。無向グラフへ辺を追加する場合の連結性にも使えます。辺そのものを保存するグラフではありません。

## 最小例

```nim
import atcoder/dsu
let d = initDSU(4)
discard d.merge(0, 1)
doAssert d.same(0, 1)
doAssert not d.same(0, 2)
doAssert d.size(0) == 2
let alias = d
discard alias.merge(1, 2)
doAssert d.size(0) == 3
doAssert d.groups().len == 2
```

## APIと所有権

`initDSU(n)`は0..n-1のn個の単独集合を作ります。`merge(a,b)`は併合後の代表元を返し、戻り値はdiscard可能です。既に同じ集合ならその代表元です。`same(a,b)`は同じ集合か、`leader(a)`は代表元、`size(a)`はaの属する成分の頂点数を返します。代表元は最小番号とは限らず、併合で変わります。

**DSUはref objectです。** `let other = d`は独立snapshotではなく同じ構造への別参照になります。let変数からもmergeでき、leader/same/sizeの照会も経路圧縮で内部を更新します。永続性・rollbackはこのAPIの機能ではありません。必要ならPersistent DSU等と使い分けてください。

`groups()`は成分ごとの頂点seqをまとめて返します。外側・内側の順序には依存しないでください。空DSUのgroupsは空です。

## 制約と計算量

nは非負でO(n)領域を確保できる必要があります。頂点を取る操作は0≤a,b<nが前提です。構築はO(n)。union by sizeと経路圧縮によりmerge/same/leader/sizeはならしO(α(n))、groupsは固定した親の森を全走査・圧縮するためO(n)時間、追加・結果領域O(n)です。

## 日本語API（試験的）

<!-- NIM_ACL_JAPANESE_FACADE_V1 -->
~~~nim
import "atcoder/extra/ja/structure/素集合データ構造"
var uf = 素集合データ構造を初期化(4)
discard uf.併合(0, 1)
doAssert uf.同じ集合か(0, 1)
~~~
正式APIの`initDSU`, `merge`, `same`, `leader`, `size`, `groups`も維持しています。
<!-- /NIM_ACL_JAPANESE_FACADE_V1 -->

## 既存の検証問題

@{example.dsu_practice}
