import std/strutils
import atcoder/extra/math/bigint
let a = initBigInt("1" & repeat('0',1159) & "1")
let b = initBigInt("-1" & repeat('0',1159) & "1")
doAssert $(a*b) == "-1" & repeat('0',1159) & "2" & repeat('0',1159) & "1"
