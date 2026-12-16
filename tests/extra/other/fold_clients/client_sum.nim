import atcoder/extra/other/fold_operators
proc sum*(data: seq[int]): int = data.allSum()
proc aggregate*(data: seq[int]): int = data.foldAssociative(`+`)
