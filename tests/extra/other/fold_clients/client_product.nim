import atcoder/extra/other/fold_operators
proc product*(data: seq[int]): int = data.allProd()
proc aggregate*(data: seq[int]): int = data.foldAssociative(`*`)
