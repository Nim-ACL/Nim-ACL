import gmp
import atcoder/extra/other/decimal_gmp
proc rawArgument(x: var ref mpf_t) =
  doAssert x != nil
proc genericIdentity[T](x:T): T = x
let constructor: proc(a:float; prec:int): ref mpf_t = newDecimal
let explicitCopy: proc(x:ref mpf_t): Decimal = clone
var value=constructor(1.25,256)
rawArgument(value)
let converted: Decimal = toDecimal(2)
doAssert mpf_get_d(converted[])==2.0
let aliasing: Decimal = genericIdentity(value)
var isolated = explicitCopy(value)
doAssert cast[pointer](aliasing)==cast[pointer](value)
doAssert cast[pointer](isolated)!=cast[pointer](value)
doAssert mpf_get_prec(isolated[])==mpf_get_prec(value[]) and mpf_get_prec(value[])>=256
discard value += newDecimal(1.0)
doAssert mpf_get_d(aliasing[])==2.25 and mpf_get_d(isolated[])==1.25
value = nil
doAssert mpf_get_d(aliasing[])==2.25
var moved = move(isolated)
doAssert mpf_get_d(moved[])==1.25 and isolated==nil
finalizeDecimal(moved)
finalizeDecimal(moved)
var uninitialized: Decimal
doAssert uninitialized==nil and nil==uninitialized and moved!=nil
doAssert cast[pointer](uninitialized.clone())==nil
moved.init(128)
doAssert mpf_get_d(moved[])==0.0
