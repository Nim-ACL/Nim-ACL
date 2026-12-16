import client_product, client_sum
import atcoder/extra/other/[fold, fold_operators]
let x = @[2,3,5]
let plain: proc(v:seq[int], f:proc(a,b:int):int):int = fold.fold_associative[int]
doAssert plain(x, proc(a,b:int):int=a+b) == 10
doAssert fold_operators.foldAssociative(x, `+`) == 10
doAssert client_product.aggregate(x) == 30
doAssert client_sum.aggregate(x) == 10
doAssert product(x) == 30 and sum(x) == 10
echo "module boundaries passed"
