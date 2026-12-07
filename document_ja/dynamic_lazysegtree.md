# DynamicLazySegTree

区間更新・区間集約を、実行時に指定する演算と作用で扱います。長さは初期化時に固定されます。
座標を追加できる疎な木とは異なります。

## 最小限の使用例 / Example

以下は区間加算・区間和です。sumと長さをまとめ、空区間の長さを0にします。

```nim
import atcoder/dynamic_lazysegtree
type Node = tuple[sum, len: int]
proc op(a, b: Node): Node = (a.sum+b.sum, a.len+b.len)
proc e(): Node = (0,0)
proc mapping(f: int, x: Node): Node = (x.sum+f*x.len, x.len)
proc composition(newer, older: int): int = newer+older
proc id(): int = 0
var st = init_lazy_segtree[Node,int](
  @[(1,1),(2,1),(3,1),(4,1),(5,1)], op,e,mapping,composition,id)
st.apply(1..<4, 10)
doAssert st.prod(0..<5).sum == 45
doAssert st.prod(1..3).sum == 39
doAssert st.get(2).sum == 13
doAssert st.prod(2..<2) == e()
```

## import

```nim
import atcoder/dynamic_lazysegtree
```

## コンストラクタ / Constructors

```nim
init_lazy_segtree[S,F](v: seq[S], op: proc(a,b:S):S, e: proc():S,
  mapping: proc(f:F,x:S):S, composition: proc(f,g:F):F, id: proc():F)
init_lazy_segtree[S,F](n: int, op, e, mapping, composition, id)
```

Sは集約値、Fは作用です。列v、またはn個のeから構築します。`n >= 0`。
長さnのconstructorは例の`(sum:0,len:1)`を作るものではなく、eの`(0,0)`を並べます。
零の実要素n個が必要なら、len=1の列を渡すか各点をsetしてください。

## set / get

`st.set(p,x)`、`st.get(p)`は一点の更新・取得。`0 <= p < n`、O(log n)。
getも遅延作用をpushするため、木をvarとして保持します。

## prod

`st.prod(l..r)`は閉区間、`st.prod(l..<r)`は半開区間です。
Nimが`l..<r`を`l .. (r-1)`というSliceへ変換します。手動のr-1変換は不要です。
半開区間は`0 <= l <= r <= n`、閉区間は`0 <= l <= r < n`。
空区間ではeを返します。順序を保ち、O(log n)。木はvarが必要です。

## apply

`st.apply(p,f)`は一点、`st.apply(l..<r,f)`または`st.apply(l..r,f)`は区間へ適用します。
点と区間の境界条件は上と同じで、空区間は何もしません。O(log n)。

## all_prod

`st.all_prod()`は全体の集約をO(1)で返します。n=0ではeです。

## max_right / min_left

`st.max_right(l,g)`はgを満たす`[l,r)`の最大r、`st.min_left(r,g)`は最小lを返します。
端点は0..n。`g(e()) == true`、同じ入力に対する同じ判定、区間拡張に対する単調性が必要です。
O(log n)。これらの取得も木をvarとして保持します。

## 契約と計算量 / Contracts

- opは結合的でeは単位元。mapping(id(),x)=x。
- mappingはopを保ちます。例のNodeはlen=0の空区間も保つよう設計しています。一般の作用へmapping(f,e)=eを追加条件とはしません。
- **composition(newer,older)は先にolder、次にnewer**。加算だけでは順序の誤りが隠れるため、アフィン作用等でも確認してください。
- compositionは結合的、idは恒等作用。使用中にcallbackの演算の意味を変更しません。
- 構築と記憶域はO(max(1,n))。要素のcopyとcallbackをO(1)とした計算量です。
- `Slice[int]`のAPIです。他moduleの末尾添字拡張を無条件に適用しません。
- `update`、`push`、`all_apply`もexportされていますが内部ノード添字を扱います。通常はset/apply等を使います。

実行時callbackが不要なら[通常のLazySegTree](lazysegtree.html)、モノイド型なら
[Monoid SegTree](extra/structure/monoid_segtree.html)、構造の選択には
[区間クエリガイド](guide/range_queries.html)を参照してください。
作用の契約は[ACL公式仕様](https://atcoder.github.io/ac-library/production/document_en/lazysegtree.html)も参照してください。
練習: [Range Affine Range Sum](https://judge.yosupo.jp/problem/range_affine_range_sum)。
