# 永続配列

更新前の版を残し、過去の版から別の更新を分岐できます。

## 最小実行例

```nim
import atcoder/extra/structure/persistent_array
var first = initPersistentArray[int](@[3, 1, 4, 1, 5])
var second = first
first[2] = 7
second[3] = 9
doAssert first[2] == 7 and second[2] == 4
doAssert first[3] == 1 and second[3] == 9
# Snapshot retains references inside T; it is not a recursive deep copy.
type Payload = ref object
  value: int
let payload = Payload(value: 2)
let refs = initPersistentArray[Payload](@[payload])
let snapshot = refs
payload.value = 8
doAssert refs[0].value == 8 and snapshot[0].value == 8
var sparse = initPersistentArray[int](@[])
sparse[int.high] = 42
doAssert sparse[int.high] == 42
```

## 推奨API・所有権

`initPersistentArray[T](seq)`、`a[k]`、`a[k]=value`を使います。`var b=a`はrootをO(1)で共有し、更新時に必要な経路だけをcopyするため、bを別に更新してもaの値は変わりません。T内部のref/ptrを再帰的に複製する機能ではなく、payloadを直接変更すれば両版から見えます。公開root/nodeを直接書き換えると永続性の保証を破ります。

## 前提条件・計算量

長さは保持しません。非負添字への書込みは必要な経路を作り、初期seq外も更新できます。未構築位置の読出しはnil参照になりえます。負添字は契約外です。通常の連続配列として使う場合は初期seqの0..<lenを管理してください。空seqでも書込みから開始できます。

分岐数8（LOG=3）のtrieです。構築はO(n log n)時間/O(n)node、参照・更新はO(log_8(k+1)+1)。更新ごとにその経路分のnodeを確保します。版の保持自体はrootを持つだけでO(1)。古い「log_3」との記載は分岐数と一致しないため修正しました。

## 使い分け

過去の版へ分岐する配列に向きます。最新状態だけならseq、区間集約が必要なら永続Segment Tree等を検討します。
