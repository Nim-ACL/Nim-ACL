import std/streams
import atcoder/extra/other/reader
proc eof(stream: Stream): bool =
  try:
    discard stream.nextString()
  except EOFError:
    return true
for input in [""," \n\r\t"]:
  doAssert eof(newStringStream(input))
let source = newStringStream(" +0\t-2147483648\r\n+2.5 eNd")
doAssert source.nextInt()==0
doAssert source.nextInt()== -2147483648
doAssert source.nextFloat()==2.5
doAssert source.nextString()=="eNd"
doAssert eof(source)
type Key = object
  id: int
proc `$`(key: Key): string = $key.id & "k"
doAssert toStr(newSeq[string]()) == ""
doAssert toStr(@["a", "", "b"]) == "a  b"
doAssert toStr(@[Key(id:7), Key(id: -2)]) == "7k -2k"
doAssert print0(-3, @[2,-1], "x", sep="|") == "-3|2 -1|x\n"
