discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/string/run_length_compress

let words = "aaabcccc"
let mask = @[7,7,2,2,2,7]
let encoded = run_length_compress.encode(words)
let encodedSeq = run_length_compress.encode(mask)
doAssert encoded== @[('a',3),('b',1),('c',4)]
doAssert encodedSeq== @[(7,2),(2,3),(7,1)]
doAssert run_length_compress.decode(encoded)==words
doAssert run_length_compress.decode(encodedSeq)==mask
doAssert run_length_compress.decode(@[("ab",2),("x",3)]) == @["abab","xxx"]
