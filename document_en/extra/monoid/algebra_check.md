# Local algebra checks

`checkMonoid`, `checkGroup`, `checkSemiring` and `checkLazyAction` check laws on supplied nonempty samples. The first failure records the law, operands, actual value and expected value. Callers can enumerate a small finite domain or generate reproducible samples. Passing samples do not establish the laws on the entire type.

For lazy actions, `composition(f,g)` means apply g, then f. Associativity and distributivity checks take cubic time in the sample count.
