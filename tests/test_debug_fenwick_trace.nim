import std/[random, options, sequtils]
import atcoder/[fenwicktree, modint]
import atcoder/extra/debug/[fenwick_trace, stress_test, shrink_case]
type Op = tuple[update:bool, a,b:int]
type Case = tuple[n:int, ops:seq[Op]]
proc generate(rng:var Rand):Case =
  result.n=rng.rand(1..12)
  for i in 0..<40:
    let l=rng.rand(result.n)
    if l<result.n and rng.rand(1)==1:
      result.ops.add (true,l,rng.rand(-20..20))
    else: result.ops.add (false,l,rng.rand(l..result.n))
proc fast(c:Case,bad=false):seq[int] =
  var f=initFenwickTree[int](c.n)
  when defined(naclTraceDS):
    var log=initExecutionTrace(200)
  observeFenwick(log,f)
  for i,o in c.ops:
    traceFenwickOperation(log,$i):
      if o.update: f.add(o.a,o.b)
      else:
        let value=f.sum(o.a..<(if bad: max(o.a,o.b-1) else: o.b))
        result.add value
        checkpointFenwick(log,i,"sum",value)
proc reference(c:Case):seq[int] =
  var a=newSeq[int](c.n)
  for o in c.ops:
    if o.update: a[o.a]+=o.b
    else:
      var v=0
      for i in o.a..<o.b: v+=a[i]
      result.add v
doAssert stressTest(generate,proc(c:Case):seq[int]=fast(c),reference,500,882).isNone
let initial:seq[Op]= @[(true,0,3),(true,1,-2),(false,0,1),(true,2,5),(false,0,3)]
let shrunk=shrinkSeq(initial,proc(ops:seq[Op]):bool=fast((3,ops),true)!=reference((3,ops)))
doAssert shrunk.value.len==2
var empty=initFenwickTree[int](0)
doAssert empty.sum(0..<0)==0
var f=initFenwickTree[int](1)
f.add(0,-7)
doAssert f.sum(0..<1)== -7 and f.sum(1..<1)==0
var mf=initFenwickTree[modint998244353](2)
mf.add(0,modint998244353.init(7))
mf.add(1,modint998244353.init(9))
doAssert mf.sum(0..<2).val==16
echo "Fenwick 500 sequences, shrink ",initial.len," -> ",shrunk.value.len
# A non-native coefficient with observable arithmetic and formatting.
type Coeff = distinct int
var plusCalls, minusCalls, formatCalls:int
proc `+=`(a:var Coeff,b:Coeff) =
  inc plusCalls
  a=Coeff(int(a)+int(b))
proc `-`(a,b:Coeff):Coeff =
  inc minusCalls
  Coeff(int(a)-int(b))
proc `$`(a:Coeff):string =
  inc formatCalls
  $int(a)
proc calc(traced:bool):tuple[value,plus,minus,formatted:int] =
  plusCalls=0;minusCalls=0;formatCalls=0
  var f=initFenwickTree[Coeff](4)
  when defined(naclTraceDS):
    var log=initExecutionTrace(100)
  var value:Coeff
  if traced:
    observeFenwick(log,f)
    traceFenwickOperation(log,"custom"):
      f.add(0,Coeff(7))
      f.add(2,Coeff(-2))
      value=f.sum(0..<4)
  else:
    f.add(0,Coeff(7))
    f.add(2,Coeff(-2))
    value=f.sum(0..<4)
  (int(value),plusCalls,minusCalls,formatCalls)
doAssert calc(true)==calc(false)
doAssert calc(true).formatted==0
echo "custom operations preserved"

# A user macro must not be expanded twice merely because tracing is enabled.
import std/macros
type MacroCoeff = distinct int
var expansions {.compileTime.}: int
macro `+=`(a,b:MacroCoeff):untyped =
  inc expansions
  result=quote do:
    `a`=MacroCoeff(int(`a`)+int(`b`))
proc `-`(a,b:MacroCoeff):MacroCoeff = MacroCoeff(int(a)-int(b))
var macroTree=initFenwickTree[MacroCoeff](2)
when defined(naclTraceDS):
  var macroLog=initExecutionTrace(100)
traceFenwickOperation(macroLog,"macro add"):
  macroTree.add(0,MacroCoeff(4))
traceFenwickOperation(macroLog,"macro sum"):
  doAssert int(macroTree.sum(0..<2))==4
static:
  doAssert expansions==2
