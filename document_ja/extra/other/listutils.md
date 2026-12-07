# 双方向連結リストの分割・連結

標準`DoublyLinkedList`のnodeを付け替えて、splitとmergeをO(1)で行います。値の再配置やコピーによるsnapshotは作りません。

`split(f,nd)`はnd以降を返し、fにはそれより前を残します。ndは非nilでfに実際に属するnodeとしてください。headで分割すればfは空になります。

`merge(f,t)`はtをfの末尾へ連結します。**tを空にする処理はありません。** 連結後のtは同じnodeを指すので、独立したリストとして変更しないでください。fが非空ならtも非空が必要です。自己連結・重なったnodeの連結は禁止です。値型・参照型の寿命は標準リストnodeと同じです。順序付き検索が必要ならset/mapや平衡木を選びます。

## 最小例

```nim
import std/lists
import atcoder/extra/other/listutils
var a = initDoublyLinkedList[int]()
a.append 1
a.append 2
var b = a.split(a.head.next)
doAssert a.head.value == 1 and a.tail.value == 1
doAssert b.head.value == 2
a.merge(b)
doAssert a.head.value == 1 and a.tail.value == 2
```
