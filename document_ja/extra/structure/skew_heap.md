# Skew Heap

複数の優先度付きキューを併合し、全要素への遅延加算を扱います。

## 最小実行例

```nim
import atcoder/extra/structure/skew_heap
let heap = initSkewHeap[int, int]()
var first = heap.makeheap()
var second = heap.makeheap()
heap.push(first, 8)
heap.push(first, 3)
heap.push(second, 5)
heap.add(first, 2)
var root = heap.merge(first, second)
doAssert heap.top(root) == 5
doAssert heap.pop(root) == 5
doAssert heap.pop(root) == 5
doAssert heap.pop(root) == 10
doAssert heap.empty(root)
```

## 推奨API

`initSkewHeap[T,E]()`は最小値優先、rev=trueは最大値優先です。heapは演算設定、`makeheap()`の戻り値が根です。push/popはvar rootを更新するため、別々に保持します。`merge(a,b)`の戻り値を新しい根へ代入し、`top(root)`、`pop(root)`、`empty(root)`、`add(root, lazy)`を使います。

## 前提条件・計算量

空rootのtop/popは禁止です。既定のT/Eは加算可能で、Eは0の構築/比較が必要。g/hを渡すconstructorもありますが、lazyの単位元は既存実装では0に固定されています。gは比較順序を保ち、hは遅延作用を正しく合成する必要があります。任意の演算tupleを無条件に渡せるわけではありません。

merge/push/popは償却O(log n)、最悪O(n)。top/add/emptyはO(1)で、再帰の深さには最悪の高さ分のstackを使います。演算と比較をO(1)とした費用です。

## 所有権・使い分け

Nodeはrefで、merge/遅延伝播は既存nodeを破壊的に変更します。併合前のrootは独立snapshotではなく、同じnodeを含む二つのrootをmergeしてはいけません。popしたrootを古いaliasから再利用しません。単一queueで併合や一括作用が不要ならstd/heapqueueの方が簡潔です。
