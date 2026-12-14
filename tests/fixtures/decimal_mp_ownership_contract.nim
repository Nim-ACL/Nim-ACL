import std/[math as reference, strutils]
import decimal/[decimal, decimal_lowlevel]
import atcoder/extra/other/decimal_mp as publicDecimal
{.compile: "mpdecimal_abi.c".}

proc mpdec_num_size(): csize_t {.importc,cdecl.}
proc mpdec_num_align(): csize_t {.importc,cdecl.}
proc mpdec_num_data_offset(): csize_t {.importc,cdecl.}
proc mpdec_context_size(): csize_t {.importc,cdecl.}
proc mpdec_context_round_offset(): csize_t {.importc,cdecl.}
doAssert csize_t(sizeof(mpd_t)) == mpdec_num_size()
doAssert csize_t(alignof(mpd_t)) == mpdec_num_align()
doAssert csize_t(offsetOf(mpd_t,data)) == mpdec_num_data_offset()
doAssert csize_t(sizeof(mpd_context_t)) == mpdec_context_size()
doAssert csize_t(offsetOf(mpd_context_t,round)) == mpdec_context_round_offset()

proc close(actual: DecimalType, expected: float) =
  doAssert abs(parseFloat($actual)-expected) < 1e-13
DecimalType.initPrec(30)
let whole = publicDecimal.toDecimal(3)
let parsed = publicDecimal.toDecimal("0.25")
close(whole,3.0)
close(parsed,0.25)
close(publicDecimal.calcPi[DecimalType](),PI)
close(publicDecimal.hypot(whole,newDecimal(4)),5.0)
close(publicDecimal.pow(whole,newDecimal(3)),27.0)
close(publicDecimal.round(newDecimal("2.5")),3.0)
close(publicDecimal.round(newDecimal("3.5")),4.0)
for x in [-0.5,-0.25,0.0,0.25,0.5]:
  let input = newDecimal($x)
  let shared = input
  let independent = clone(input)
  doAssert cast[pointer](input) == cast[pointer](shared)
  doAssert cast[pointer](input) != cast[pointer](independent)
  close(publicDecimal.sin_impl(input),reference.sin(x))
  close(shared,x)
  close(publicDecimal.sin(input),reference.sin(x))
  close(publicDecimal.cos(input),reference.cos(x))
  close(publicDecimal.tan(input),reference.tan(x))
  close(publicDecimal.sinh(input),reference.sinh(x))
  close(publicDecimal.cosh(input),reference.cosh(x))
  close(publicDecimal.arcsin(input),reference.arcsin(x))
  close(publicDecimal.arccos(input),reference.arccos(x))
  close(publicDecimal.arctan(input),reference.arctan(x))
  doAssert shared == independent
close(publicDecimal.arctan2(newDecimal("1"),newDecimal("-1")),3*PI/4)

var context:mpd_context_t
mpd_defaultcontext(addr context)
doAssert mpd_qsetprec(addr context, 6) != 0
doAssert mpd_qsetround(addr context, MPD_ROUND_HALF_EVEN) != 0
var status:uint32
var bad = newDecimal()
mpd_qset_string(bad[], "invalid", addr context, addr status)
doAssert (status and uint32(MPD_Conversion_syntax)) != 0 and mpd_isnan(bad[]) != 0
