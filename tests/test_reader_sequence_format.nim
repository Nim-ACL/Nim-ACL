import atcoder/extra/other/reader
type Item = object
  key: int
proc `$`(item: Item):string = "key=" & $item.key
doAssert reader.toStr(@[3,-2,0]) == "3 -2 0"
doAssert reader.toStr(newSeq[int]()) == ""
doAssert reader.toStr(@[Item(key:4), Item(key:7)]) == "key=4 key=7"
doAssert reader.toStr(7) == "7"
doAssert print0(7, @[2,4], "ok", sep=":") == "7:2 4:ok\n"
