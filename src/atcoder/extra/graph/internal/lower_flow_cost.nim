import atcoder/extra/numeric/[int128, int256]

type LowerFlowCostSum*[Cost] = object
  narrow: Cost
  wide: Int256
  hasWide: bool

func tryAddFlowCost[Cost: SomeSignedInt](total: var Cost, term: Cost): bool =
  if term > 0 and total > Cost.high - term: return false
  if term < 0 and total < Cost.low - term: return false
  total += term
  true

func tryAccumulateFlowCost[Cap, Cost: SomeSignedInt](total: var Cost,
    amount: Cap, unit: Cost): bool =
  if amount == 0 or unit == 0: return true
  if uint64(amount) > uint64(Cost.high): return false
  let factor = Cost(amount)
  if unit > Cost.high div factor or unit < Cost.low div factor: return false
  tryAddFlowCost(total, factor * unit)

func checkedPublishedFlowCost[Cost: SomeSignedInt](value: Int256, kind: typedesc[Cost]): Cost =
  if `<`(value,toInt256(int64(Cost.low))) or
      `<`(toInt256(int64(Cost.high)),value):
    raise newException(OverflowDefect, "lower-bound flow cost is outside Cost")
  when sizeof(Cost) <= sizeof(int):
    Cost(toInt(value))
  else:
    let lowWord = uint64(cast[uint32](toInt32(value)))
    let highWord = uint64(cast[uint32](toInt32(`shr`(value,32))))
    Cost(cast[int64]((highWord shl 32) or lowWord))


proc addTerm*[Cap, Cost: SomeSignedInt](sum: var LowerFlowCostSum[Cost], amount: Cap, unit: Cost) =
  if amount == 0 or unit == 0: return
  if sum.hasWide:
    sum.wide += toInt256(int64(amount)) * toInt256(int64(unit))
  elif not tryAccumulateFlowCost(sum.narrow,amount,unit):
    sum.hasWide = true
    sum.wide = toInt256(int64(sum.narrow)) + toInt256(int64(amount)) * toInt256(int64(unit))

func finish*[Cap, Cost, WorkCost: SomeSignedInt](sum: LowerFlowCostSum[Cost], amount: Cap,
    increment, sourcePotential, targetPotential: WorkCost): Cost =
  var total = sum.narrow
  if not sum.hasWide and (amount == 0 or sourcePotential == targetPotential) and
      int64(increment) in int64(Cost.low)..int64(Cost.high) and
      tryAddFlowCost(total,Cost(increment)):
    return total
  var value = if sum.hasWide: sum.wide else: toInt256(int64(sum.narrow))
  value += toInt256(int64(increment))
  if amount != 0:
    let delta = toInt256(int64(targetPotential)) - toInt256(int64(sourcePotential))
    value += delta * toInt256(int64(amount))
  checkedPublishedFlowCost(value,Cost)


type BoundedWideDistance* = Int128
type BoundedWideTotal* = Int256

func wideDistance*[T: SomeSignedInt](value:T): BoundedWideDistance =
  toInt128(int64(value))

func finishWide*[Cap, Cost: SomeSignedInt](sum: LowerFlowCostSum[Cost], amount: Cap,
    increment: BoundedWideTotal, sourcePotential,targetPotential: BoundedWideDistance): Cost =
  var value = if sum.hasWide: sum.wide else: toInt256(int64(sum.narrow))
  value += increment
  if amount != 0:
    value += (toInt256(targetPotential) - toInt256(sourcePotential)) * toInt256(int64(amount))
  checkedPublishedFlowCost(value,Cost)

func distanceAdd*(a,b:BoundedWideDistance):BoundedWideDistance = a+b
func distanceSub*(a,b:BoundedWideDistance):BoundedWideDistance = a-b
func distanceNegate*(a:BoundedWideDistance):BoundedWideDistance = -a

func nonnegativeDistance*(a:BoundedWideDistance):bool = a >= toInt128(0'i64)
