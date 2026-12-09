type Label* = object
  value*: int

proc `+=`*(a: var Label; b: Label) =
  a.value += b.value

proc `-=`*(a: var Label; b: Label) =
  a.value -= b.value
