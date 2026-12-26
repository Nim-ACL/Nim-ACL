when not declared(ATCODER_EXTRA_DEBUG_LAZY_LAWS_HPP):
  const ATCODER_EXTRA_DEBUG_LAZY_LAWS_HPP* = 1
  import std/options
  import atcoder/extra/monoid/algebra_check
  import atcoder/extra/debug/shrink_case
  export options, algebra_check

  type ReducedLazyFailure*[S,F] = object
    values*: seq[S]
    actions*: seq[F]
    failure*: AlgebraFailure
    attempts*, accepted*: int

  proc diagnoseLazyAction*[S,F](values: openArray[S], actions: openArray[F],
      op: proc(a,b:S):S, e:S, mapping: proc(f:F,x:S):S,
      composition: proc(f,g:F):F, id:F): Option[AlgebraFailure] =
    ## Add the monoid side to ambiguous identity/associativity diagnostics.
    result = checkLazyAction(values,actions,op,e,mapping,composition,id)
    if result.isSome and result.get.law in ["left identity","right identity","associativity"]:
      var failure = result.get
      let inValues = checkMonoid(values,op,e).isSome
      failure.law = (if inValues: "value monoid: " else: "action monoid: ") & failure.law
      result = some(failure)

  proc shrinkLazyActionFailure*[S,F](values: seq[S], actions: seq[F],
      op: proc(a,b:S):S, e:S, mapping: proc(f:F,x:S):S,
      composition: proc(f,g:F):F, id:F,
      simplerValue: proc(x:S):seq[S] = nil,
      simplerAction: proc(x:F):seq[F] = nil,
      maxAttempts = 1000): Option[ReducedLazyFailure[S,F]] =
    ## Reduce finite failing sample sets while preserving the first failed law.
    ## A passing check on finite samples is not a mathematical proof.
    doAssert maxAttempts >= 0
    let starting = diagnoseLazyAction(values,actions,op,e,mapping,composition,id)
    if starting.isNone: return none(ReducedLazyFailure[S,F])
    let law = starting.get.law
    proc sameFailure(v:seq[S], a:seq[F]):bool =
      if v.len == 0 or a.len == 0: return false
      let failure = diagnoseLazyAction(v,a,op,e,mapping,composition,id)
      failure.isSome and failure.get.law == law
    let reducedActions = shrinkSeq(actions,
      proc(a:seq[F]):bool = sameFailure(values,a),
      simpler=simplerAction,maxAttempts=maxAttempts)
    let reducedValues = shrinkSeq(values,
      proc(v:seq[S]):bool = sameFailure(v,reducedActions.value),
      simpler=simplerValue,maxAttempts=maxAttempts-reducedActions.attempts)
    let final = diagnoseLazyAction(reducedValues.value,reducedActions.value,
      op,e,mapping,composition,id)
    some(ReducedLazyFailure[S,F](values:reducedValues.value,
      actions:reducedActions.value,failure:final.get,
      attempts:reducedActions.attempts+reducedValues.attempts,
      accepted:reducedActions.accepted+reducedValues.accepted))
