when not declared ATCODER_EXTRA_NUMERIC_LONG_DOUBLE_HPP:
  const ATCODER_EXTRA_NUMERIC_LONG_DOUBLE_HPP* = 1

  type LongDouble* = object
    significand: uint64
    signExponent: uint16

  const
    leading = 1'u64 shl 63
    exponentMask = 0x7fff'u16
    signMask = 0x8000'u16
    LongDoubleNative* = defined(linux) and defined(amd64) and
      (defined(gcc) or defined(clang)) and not defined(longDoubleSoftware) and
      not defined(longDoubleIntegerCore) and not defined(longDoubleMpfrOracle)
    longDoubleEpsilon* = LongDouble(significand: leading, signExponent: 16320)
    longDoublePi* = LongDouble(significand: 0xc90fdaa22168c235'u64, signExponent: 16384)
    longDoubleInf* = LongDouble(significand: leading, signExponent: exponentMask)
    longDoubleNan* = LongDouble(significand: leading or (leading shr 1), signExponent: exponentMask)

  func fromLongDoubleBits*(significand: uint64, signExponent: uint16): LongDouble =
    let exponent = signExponent and exponentMask
    if ((significand and leading) != 0) != (exponent != 0):
      raise newException(ValueError, "noncanonical extended-precision encoding")
    LongDouble(significand: significand, signExponent: signExponent)

  func toBits*(x: LongDouble): tuple[significand:uint64,signExponent:uint16] =
    (x.significand, x.signExponent)
  func signBit*(x: LongDouble): bool = (x.signExponent and signMask) != 0
  func isNaN*(x: LongDouble): bool =
    (x.signExponent and exponentMask) == exponentMask and x.significand != leading
  func isInf*(x: LongDouble): bool =
    (x.signExponent and exponentMask) == exponentMask and x.significand == leading
  func `-`*(x: LongDouble): LongDouble =
    LongDouble(significand: x.significand, signExponent: x.signExponent xor signMask)
  func abs*(x: LongDouble): LongDouble =
    LongDouble(significand: x.significand, signExponent: x.signExponent and exponentMask)
  func `==`*(a,b: LongDouble): bool =
    not (a.isNaN or b.isNaN) and
      (a.toBits == b.toBits or (a.significand == 0 and b.significand == 0))
  func `<`*(a,b: LongDouble): bool =
    if a.isNaN or b.isNaN or a == b: return false
    if a.signBit != b.signBit: return a.signBit
    let ax = a.signExponent and exponentMask
    let bx = b.signExponent and exponentMask
    if a.signBit:
      ax > bx or (ax == bx and a.significand > b.significand)
    else:
      ax < bx or (ax == bx and a.significand < b.significand)
  func `<=`*(a,b: LongDouble): bool = a < b or a == b

  func initLongDouble*(u:uint64): LongDouble =
    if u == 0: return
    var bits = u
    var exponent = 16446'u16
    while (bits and leading) == 0:
      bits = bits shl 1
      dec exponent
    LongDouble(significand: bits, signExponent: exponent)

  func initLongDouble*(v:SomeSignedInt): LongDouble =
    let n = int64(v)
    if n >= 0: initLongDouble(uint64(n))
    else: -initLongDouble(0'u64 - cast[uint64](n))

  func initLongDouble*(v: float64): LongDouble =
    ## Converts the already rounded binary64 value exactly.
    let bits = cast[uint64](v)
    let negative = (bits shr 63) != 0
    let bin = int((bits shr 52) and 0x7ff)
    let fraction = bits and 0x000fffffffffffff'u64
    if bin == 0x7ff:
      result = if fraction == 0: longDoubleInf else: longDoubleNan
    elif bin == 0:
      if fraction != 0:
        var significand = fraction
        var exponent = 16383-1022-52+63
        while (significand and leading) == 0:
          significand = significand shl 1
          dec exponent
        result = fromLongDoubleBits(significand, uint16(exponent))
    else:
      result = fromLongDoubleBits(leading or (fraction shl 11), uint16(bin-1023+16383))
    if negative: result = -result

  func toFloat64*(x: LongDouble): float64 =
    ## Rounds directly to the binary64 grid, using nearest with ties to even.
    let sign = if x.signBit: leading else: 0'u64
    if x.isInf: return cast[float64](sign or 0x7ff0000000000000'u64)
    if x.isNaN: return cast[float64](sign or 0x7ff8000000000000'u64)
    if x.significand == 0: return cast[float64](sign)
    let exponent = max(1, int(x.signExponent and exponentMask))-16383
    let shift = 11 + max(0, -1022-exponent)
    if shift > 64: return cast[float64](sign)
    let half = 1'u64 shl (shift-1)
    let tail = x.significand and (half or (half-1))
    var q = if shift == 64: 0'u64 else: x.significand shr shift
    if tail > half or (tail == half and (q and 1) != 0): inc q
    if exponent < -1022: return cast[float64](sign or q)
    # Adding the significand also carries into the exponent if rounding
    # crossed a normal boundary.
    if exponent > 1023: return cast[float64](sign or 0x7ff0000000000000'u64)
    cast[float64](sign or ((uint64(exponent+1022) shl 52)+q))

  {.emit: """
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define NACL_LD_DEC_BASE UINT32_C(1000000000)
// The ext80 extremes require at most 11515 exact decimal digits.
static int naclld_exact_digits(uint64_t sig, int power, char *digits) {
    uint32_t limb[1280];
    int count=0;
    do {
        limb[count++]=(uint32_t)(sig%NACL_LD_DEC_BASE);
        sig/=NACL_LD_DEC_BASE;
    } while (sig);
    int remaining=power<0 ? -power : power;
    while (remaining) {
        // 5^12 and 2^29 fit in a limb. A product plus carry fits uint64_t.
        int stride=power<0 ? 12 : 29;
        int take=remaining<stride ? remaining : stride;
        uint32_t multiplier=1;
        if (power<0) for (int i=0;i<take;++i) multiplier*=5;
        else multiplier<<=take;
        uint64_t carry=0;
        for (int i=0;i<count;++i) {
            uint64_t value=(uint64_t)limb[i]*multiplier+carry;
            limb[i]=(uint32_t)(value%NACL_LD_DEC_BASE);
            carry=value/NACL_LD_DEC_BASE;
        }
        if (carry) limb[count++]=(uint32_t)carry;
        remaining-=take;
    }
    char *out=digits;
    uint32_t divisor=UINT32_C(100000000);
    while (divisor>1 && limb[count-1]<divisor) divisor/=10;
    for (int i=count-1;i>=0;--i) {
        uint32_t rest=limb[i];
        for (;divisor;divisor/=10) {
            *out++=(char)('0'+rest/divisor);
            rest%=divisor;
        }
        divisor=UINT32_C(100000000);
    }
    return (int)(out-digits);
}
#undef NACL_LD_DEC_BASE

// Round the exact digit string to keep places. A carry changes the exponent.
static void naclld_decimal_round(char *digits,int *count,int *exponent,int keep) {
    if (keep>=*count) return;
    int upward=0;
    if (keep>=0 && digits[keep]>='5') {
        upward=digits[keep]>'5' || (keep && ((digits[keep-1]-'0')&1));
        for (int i=keep+1;i<*count && !upward;++i) upward=digits[i]!='0';
    }
    if (keep<=0) {
        digits[0]=upward?'1':'0';
        *exponent=upward?*exponent-keep+1:0;
        *count=1;
    } else {
        *count=keep;
        if (!upward) return;
        int i=keep-1;
        for (;i>=0 && digits[i]=='9';--i) digits[i]='0';
        if (i>=0) ++digits[i];
        else { digits[0]='1'; ++*exponent; }
    }
}

static int naclld_format(uint64_t s,uint16_t e,int prec,int fixed,char *out,int cap) {
    const int bin=e&0x7fff;
    const char *sign=(e&0x8000)?"-":"";
    if (bin==0x7fff)
        return snprintf(out,cap,"%s",s==(UINT64_C(1)<<63) ? ((e&0x8000)?"-inf":"inf") : "nan");
    char digits[11524];
    int power=(bin?bin:1)-16446;
    int count=s ? naclld_exact_digits(s,power,digits) : 1;
    if (!s) { digits[0]='0'; power=0; }
    int exponent=count-1+(power<0?power:0);
    naclld_decimal_round(digits,&count,&exponent,fixed?exponent+1+prec:prec);
    char *dst=out;
    if (*sign) *dst++='-';
    if (fixed) {
        if (exponent<0) *dst++='0';
        for (int i=exponent;i>=0;--i)
            *dst++=exponent-i<count?digits[exponent-i]:'0';
        if (prec) *dst++='.';
        for (int i=1;i<=prec;++i) {
            int index=exponent+i;
            *dst++=index>=0 && index<count?digits[index]:'0';
        }
    } else {
        while (count>1 && digits[count-1]=='0') --count;
        if (exponent < -4 || exponent>=prec) {
            *dst++=digits[0];
            if (count>1) {
                *dst++='.';
                memcpy(dst,digits+1,(size_t)(count-1));
                dst+=count-1;
            }
            int n=snprintf(dst,(size_t)(cap-(dst-out)),"e%+03d",exponent);
            return (int)(dst-out)+n;
        }
        int end=exponent-count+1;
        if (exponent<0) *dst++='0';
        for (int i=(exponent>0?exponent:0);i>=(end<0?end:0);--i) {
            int index=exponent-i;
            *dst++=index>=0 && index<count?digits[index]:'0';
            if (i==0 && end<0) *dst++='.';
        }
    }
    *dst=0;
    return (int)(dst-out);
}
""".}

  when LongDoubleNative:
    {.emit: """
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <math.h>
#include <float.h>
#if LDBL_MANT_DIG != 64 || LDBL_MAX_EXP != 16384 || __BYTE_ORDER__ != __ORDER_LITTLE_ENDIAN__
#error "Use -d:longDoubleSoftware on a non-x87 long double ABI"
#endif
static long double naclld_unpack(uint64_t s, uint16_t e) {
    long double a = 0;
    unsigned char raw[sizeof(long double)] = {0};
    memcpy(raw, &s, sizeof s); memcpy(raw+8, &e, sizeof e);
    memcpy(&a, raw, sizeof a);
    return a;
}
static void naclld_pack(long double x, uint64_t *s, uint16_t *e) {
    if (isnan(x)) { *s = UINT64_C(0xc000000000000000); *e = 0x7fff; return; }
    unsigned char raw[sizeof x];
    memcpy(raw, &x, sizeof x);
    memcpy(s, raw, 8); memcpy(e, raw+8, 2);
}
static void naclld_calc(int op, uint64_t as, uint16_t ae, uint64_t bs, uint16_t be,
                        uint64_t *s, uint16_t *e) {
    long double a = naclld_unpack(as,ae), b = naclld_unpack(bs,be), r;
    switch(op) {
    case 0: r=a+b; break; case 1: r=a-b; break;
    case 2: r=a*b; break; case 3: r=a/b; break;
    case 4: r=sqrtl(a); break; case 5: r=floorl(a); break;
    case 6: r=ceill(a); break; case 7: r=roundl(a); break;
    default: r=truncl(a); break;
    }
    naclld_pack(r,s,e);
}
static int naclld_parse(const char *text, uint64_t *s, uint16_t *e) {
    char *end;
    long double x = strtold(text,&end);
    if (text==end || *end) return 0;
    naclld_pack(x,s,e);
    return 1;
}
""".}
  elif not defined(longDoubleMpfrOracle):
    {.emit: """
#include <stdint.h>
#include <stdio.h>
#include <string.h>
typedef unsigned __int128 ld_wide;
#define LD_TOP (UINT64_C(1)<<63)
#define LD_SIGN 0x8000
#define LD_INF 0x7fff
static int ld_msb(ld_wide n) {
    uint64_t hi=(uint64_t)(n>>64);
    return hi ? 127-__builtin_clzll(hi) : 63-__builtin_clzll((uint64_t)n);
}
static int ld_power(uint16_t e) {
    int bin=e & LD_INF;
    return (bin ? bin : 1)-16446;
}
static void ld_special(uint16_t *e,uint64_t *s,int sign,int exp,uint64_t sig) {
    *s=sig; *e=(uint16_t)(sign | exp);
}
// Round n*2^power once. sticky means a nonzero fraction strictly below bit 0.
// All callers with sticky retain at least two extra bits before rounding.
static void ld_pack(ld_wide n,int power,int sticky,int sign,uint64_t *s,uint16_t *e) {
    if (!n) { ld_special(e,s,sign,0,0); return; }
    int top=ld_msb(n);
    int shift=top-63;
    if (shift < -16445-power) shift=-16445-power;
    ld_wide rounded=0;
    if (shift<=0) rounded=n<<(-shift);
    else if (shift<=128) {
        ld_wide half=(ld_wide)1<<(shift-1);
        ld_wide tail=shift==128 ? n : n & ((half-1)|half);
        rounded=shift==128 ? 0 : n>>shift;
        if (tail>half || (tail==half && (sticky || (rounded&1)))) ++rounded;
    }
    power+=shift;
    if (rounded>>64) { rounded>>=1; ++power; }
    if (power>16383-63) ld_special(e,s,sign,LD_INF,LD_TOP);
    else if (!(rounded & LD_TOP)) ld_special(e,s,sign,0,(uint64_t)rounded);
    else ld_special(e,s,sign,power+16446,(uint64_t)rounded);
}
static void naclld_calc(int op,uint64_t a,uint16_t ae,uint64_t b,uint16_t be,
                         uint64_t *s,uint16_t *e) {
    if (op==1) be^=LD_SIGN;
    int ax=ae&LD_INF, bx=be&LD_INF;
    int sa=ae&LD_SIGN, sb=be&LD_SIGN, sign=sa^sb;
    int pa=ld_power(ae),pb=ld_power(be);
    if ((ax==LD_INF && a!=LD_TOP) || (op<=3 && bx==LD_INF && b!=LD_TOP)) goto nan;
    if (op<=1) {
        if (ax==LD_INF || bx==LD_INF) {
            if (ax==bx && sa!=sb) goto nan;
            ld_special(e,s,ax==LD_INF?sa:sb,LD_INF,LD_TOP);
        } else if (!a && !b) ld_special(e,s,sa&sb,0,0);
        else if (!a) { *s=b; *e=be; }
        else if (!b) { *s=a; *e=ae; }
        else {
            if (pa<pb || (pa==pb && a<b)) {
                uint64_t t=a; a=b; b=t;
                int p=pa; pa=pb; pb=p;
                int z=sa; sa=sb; sb=z;
            }
            int gap=pa-pb;
            // At gap >=66 the smaller magnitude is strictly below even the
            // half-gap on the low side of a normal power of two.
            if (gap>=66) ld_pack(a,pa,0,sa,s,e);
            else if (gap<=64) {
                ld_wide hi=(ld_wide)a<<gap;
                ld_wide magnitude=sa==sb?hi+b:hi-b;
                ld_pack(magnitude,pb,0,magnitude?sa:0,s,e);
            } else {
                // gap=65 can affect subtraction from a power of two.
                // Move one bit from the smaller term to a fractional sticky.
                ld_wide hi=(ld_wide)a<<64;
                ld_wide low=(b>>1);
                if (sa!=sb && (b&1)) ++low;
                ld_pack(sa==sb?hi+low:hi-low,pb+1,b&1,sa,s,e);
            }
        }
    } else if (op==2) {
        if (ax==LD_INF || bx==LD_INF) {
            if (!a || !b) goto nan;
            ld_special(e,s,sign,LD_INF,LD_TOP);
        } else ld_pack((ld_wide)a*b,pa+pb,0,sign,s,e);
    } else if (op==3) {
        if ((!a && !b) || (ax==LD_INF && bx==LD_INF)) goto nan;
        if (ax==LD_INF || !b) ld_special(e,s,sign,LD_INF,LD_TOP);
        else if (!a || bx==LD_INF) ld_special(e,s,sign,0,0);
        else {
            int da=63-ld_msb(a), db=63-ld_msb(b);
            a<<=da; b<<=db;
            ld_wide numerator=(ld_wide)a<<64;
            ld_wide quotient=numerator/b;
            ld_wide fraction=(numerator%b)<<2;
            ld_pack((quotient<<2) + fraction/b,pa-pb-da+db-66,fraction%b!=0,sign,s,e);
        }
    } else if (op==4) {
        if (sa && a) goto nan;
        if (!a || ax==LD_INF) { *s=a; *e=ae; return; }
        int da=63-ld_msb(a);
        a<<=da; pa-=da;
        int shift=(pa%2)?63:64;
        ld_wide rem=(ld_wide)a<<shift, root=0, bit=(ld_wide)1<<126;
        while (bit) {
            if (rem>=root+bit) { rem-=root+bit; root=(root>>1)+bit; }
            else root>>=1;
            bit>>=2;
        }
        if (rem>root) ++root;
        ld_pack(root,(pa-shift)/2,0,0,s,e);
    } else {
        if (ax==LD_INF || !a || pa>=0) { *s=a; *e=ae; return; }
        int shift=-pa;
        uint64_t magnitude=shift>=64 ? 0 : a>>shift;
        uint64_t tail=shift>=64 ? a : a & ((UINT64_C(1)<<shift)-1);
        if ((op==5 && sa && tail) || (op==6 && !sa && tail) ||
            (op==7 && shift<=64 && tail>=(UINT64_C(1)<<(shift-1)))) ++magnitude;
        ld_pack(magnitude,0,0,sa,s,e);
    }
    return;
nan:
    ld_special(e,s,0,LD_INF,LD_TOP|(LD_TOP>>1));
}
// 128 significant decimal digits and |scale| <= 5200 need at most
// 128*log2(10) + 5200*log2(5) + 68 < 12600 bits.
#define LD_DEC_LIMBS 400
typedef struct { uint32_t limb[LD_DEC_LIMBS]; int size; } ld_decimal;
static void ld_dec_mul(ld_decimal *v,uint32_t k,uint32_t a) {
    uint64_t carry=a;
    for (int i=0;i<v->size;++i) {
        carry+=(uint64_t)v->limb[i]*k;
        v->limb[i]=(uint32_t)carry;
        carry>>=32;
    }
    if (carry) v->limb[v->size++]=(uint32_t)carry;
}
static int ld_dec_bits(const ld_decimal *v) {
    uint32_t top=v->limb[v->size-1];
    return 32*v->size-__builtin_clz(top);
}
static void ld_dec_shl(ld_decimal *v,int n) {
    while (n>=31) { ld_dec_mul(v,UINT32_C(1)<<31,0); n-=31; }
    if (n) ld_dec_mul(v,UINT32_C(1)<<n,0);
}
static int ld_dec_cmp(const ld_decimal *a,const ld_decimal *b) {
    if (a->size!=b->size) return a->size>b->size ? 1 : -1;
    for (int i=a->size-1;i>=0;--i)
        if (a->limb[i]!=b->limb[i]) return a->limb[i]>b->limb[i] ? 1 : -1;
    return 0;
}
static void ld_dec_sub(ld_decimal *a,const ld_decimal *b) {
    uint64_t borrow=0;
    for (int i=0;i<a->size;++i) {
        uint64_t t=(uint64_t)a->limb[i]-(i<b->size ? b->limb[i] : 0)-borrow;
        a->limb[i]=(uint32_t)t;
        borrow=t>>63;
    }
    while (a->size && !a->limb[a->size-1]) --a->size;
}
static int ld_parse_decimal(const char *p,int sign,uint64_t *s,uint16_t *e) {
    ld_decimal num={{0},0}, den={{1},1};
    int digits=0, fractional=0, dot=0, seen=0;
    for (; *p; ++p) {
        if (*p=='.' && !dot) { dot=1; continue; }
        if (*p<'0'||*p>'9') break;
        seen=1;
        // Bound the supported decimal input grammar and the arithmetic below.
        if (dot && ++fractional>100000) return 0;
        if (num.size || *p!='0') {
            if (++digits>128) return 0;
            ld_dec_mul(&num,10,(uint32_t)(*p-'0'));
        }
    }
    if (!seen) return 0;
    int exponent=0, exsign=1;
    if (*p=='e'||*p=='E') {
        ++p;
        if (*p=='+'||*p=='-') { if (*p=='-') exsign=-1; ++p; }
        if (*p<'0'||*p>'9') return 0;
        for (; *p>='0'&&*p<='9';++p)
            if (exponent<200000) exponent=exponent*10+(*p-'0');
    }
    if (*p) return 0;
    int scale=exsign*exponent-fractional;
    if (!num.size || digits+scale-1 < -4951) { ld_special(e,s,sign,0,0); return 1; }
    if (digits+scale-1 > 4932) { ld_special(e,s,sign,LD_INF,LD_TOP); return 1; }
    if (scale>=0) for (int i=0;i<scale;++i) ld_dec_mul(&num,5,0);
    else for (int i=scale;i<0;++i) ld_dec_mul(&den,5,0);
    // Align to [1/2,2), then extract 67 binary digits with exact remainders.
    int align=ld_dec_bits(&num)-ld_dec_bits(&den);
    if (align>=0) ld_dec_shl(&den,align);
    else ld_dec_shl(&num,-align);
    ld_wide q=0;
    for (int i=0;i<67;++i) {
        q<<=1;
        if (ld_dec_cmp(&num,&den)>=0) { ++q; ld_dec_sub(&num,&den); }
        ld_dec_mul(&num,2,0);
    }
    ld_pack(q,scale+align-66,num.size!=0,sign,s,e);
    return 1;
}
#undef LD_DEC_LIMBS
static int naclld_parse(const char *p,uint64_t *s,uint16_t *e) {
    int sign=0,power=0,sticky=0,seen=0,dot=0;
    if (*p=='-' || *p=='+') { if (*p=='-') sign=LD_SIGN; ++p; }
    if (!strcmp(p,"inf")) { ld_special(e,s,sign,LD_INF,LD_TOP); return 1; }
    if (!strcmp(p,"nan")) { ld_special(e,s,0,LD_INF,LD_TOP|(LD_TOP>>1)); return 1; }
    ld_wide n=0;
    if (p[0]=='0' && (p[1]=='x'||p[1]=='X')) {
        p+=2;
        for (; *p; ++p) {
            int d;
            if (*p=='.' && !dot) { dot=1; continue; }
            if (*p>='0' && *p<='9') d=*p-'0';
            else if (*p>='a' && *p<='f') d=*p-'a'+10;
            else if (*p>='A' && *p<='F') d=*p-'A'+10;
            else break;
            if (dot) power-=4;
            if (n>>124) { power+=4; sticky|=d!=0; }
            else n=(n<<4)|(unsigned)d;
            seen=1;
        }
        if (!seen || (*p!='p' && *p!='P')) return 0;
        ++p;
        int nsign=1,exponent=0;
        if (*p=='-' || *p=='+') { if (*p=='-') nsign=-1; ++p; }
        if (*p<'0' || *p>'9') return 0;
        for (; *p>='0' && *p<='9'; ++p) if (exponent<100000) exponent=10*exponent+(*p-'0');
        power+=nsign*exponent;
    } else return ld_parse_decimal(p,sign,s,e);
    if (*p) return 0;
    ld_pack(n,power,sticky,sign,s,e);
    return 1;
}
""".}
  else:
    {.passL: "-lmpfr -lgmp".}
    {.emit: """
#include <stdint.h>
#define MPFR_USE_INTMAX_T
#include <mpfr.h>
typedef struct { mpfr_exp_t emin,emax; mpfr_flags_t flags; } naclld_scope;
static naclld_scope naclld_begin(void) {
    naclld_scope saved = {mpfr_get_emin(),mpfr_get_emax(),mpfr_flags_save()};
    mpfr_set_emin(-16444); mpfr_set_emax(16384);
    return saved;
}
static void naclld_end(naclld_scope saved) {
    mpfr_set_emin(saved.emin); mpfr_set_emax(saved.emax);
    mpfr_flags_restore(saved.flags,MPFR_FLAGS_ALL);
}
static void naclld_unpack(mpfr_t x,uint64_t s,uint16_t e) {
    int exponent = e & 0x7fff;
    int sign = (e & 0x8000) ? -1 : 1;
    if (exponent==0x7fff) {
        if (s==UINT64_C(0x8000000000000000)) mpfr_set_inf(x,sign);
        else mpfr_set_nan(x);
    } else if (!s) mpfr_set_zero(x,sign);
    else {
        mpfr_set_uj_2exp(x,s,(exponent ? exponent : 1) - 16446,MPFR_RNDN);
        if (sign<0) mpfr_neg(x,x,MPFR_RNDN);
    }
}
static void naclld_pack(mpfr_t x,uint64_t *s,uint16_t *e) {
    *e = mpfr_signbit(x) ? 0x8000 : 0;
    if (mpfr_nan_p(x)) { *e=0x7fff; *s=UINT64_C(0xc000000000000000); }
    else if (mpfr_inf_p(x)) { *e|=0x7fff; *s=UINT64_C(0x8000000000000000); }
    else if (mpfr_zero_p(x)) *s=0;
    else {
        mpfr_exp_t exponent=mpfr_get_exp(x);
        int bin=exponent < -16381 ? 0 : (int)(exponent+16382);
        *e|=(uint16_t)bin;
        mpfr_abs(x,x,MPFR_RNDN);
        mpfr_mul_2si(x,x,16446-(bin ? bin : 1),MPFR_RNDN);
        *s=(uint64_t)mpfr_get_uj(x,MPFR_RNDN);
    }
}
static void naclld_calc(int op,uint64_t as,uint16_t ae,uint64_t bs,uint16_t be,
                         uint64_t *s,uint16_t *e) {
    naclld_scope saved=naclld_begin();
    mpfr_t a,b,r;
    mpfr_inits2(64,a,b,r,(mpfr_ptr)0);
    naclld_unpack(a,as,ae); naclld_unpack(b,bs,be);
    int ternary;
    switch(op) {
    case 0: ternary=mpfr_add(r,a,b,MPFR_RNDN); break;
    case 1: ternary=mpfr_sub(r,a,b,MPFR_RNDN); break;
    case 2: ternary=mpfr_mul(r,a,b,MPFR_RNDN); break;
    case 3: ternary=mpfr_div(r,a,b,MPFR_RNDN); break;
    case 4: ternary=mpfr_sqrt(r,a,MPFR_RNDN); break;
    case 5: ternary=mpfr_floor(r,a); break;
    case 6: ternary=mpfr_ceil(r,a); break;
    case 7: ternary=mpfr_round(r,a); break;
    default: ternary=mpfr_trunc(r,a); break;
    }
    mpfr_subnormalize(r,ternary,MPFR_RNDN);
    naclld_pack(r,s,e);
    mpfr_clears(a,b,r,(mpfr_ptr)0);
    naclld_end(saved);
}
static int naclld_parse(const char *text,uint64_t *s,uint16_t *e) {
    naclld_scope saved=naclld_begin();
    mpfr_t x;
    char *end;
    mpfr_init2(x,64);
    int ternary=mpfr_strtofr(x,text,&end,0,MPFR_RNDN);
    int good=text!=end && !*end;
    if (good) {
        mpfr_subnormalize(x,ternary,MPFR_RNDN);
        naclld_pack(x,s,e);
    }
    mpfr_clear(x); naclld_end(saved);
    return good;
}
""".}

  proc calc(op:cint, a:uint64, ae:uint16, b:uint64, be:uint16,
            r:ptr uint64, re:ptr uint16) {.importc:"naclld_calc",nodecl.}
  proc parseImpl(text:cstring, r:ptr uint64, e:ptr uint16):cint {.importc:"naclld_parse",nodecl.}
  proc formatImpl(s:uint64,e:uint16,prec,fixed:cint,text:cstring,cap:cint):cint
    {.importc:"naclld_format",nodecl.}

  proc evaluate(op:cint,a,b: LongDouble): LongDouble =
    calc(op,a.significand,a.signExponent,b.significand,b.signExponent,
         addr result.significand,addr result.signExponent)

  proc parseLongDouble*(text:string):LongDouble =
    if '\0' in text or parseImpl(text.cstring,addr result.significand,addr result.signExponent)==0:
      raise newException(ValueError,"invalid extended-precision number")

  proc formatDecimal*(x: LongDouble, significantDigits: range[1..64] = 21): string =
    ## Rounds to significantDigits using ties to even. Uses scientific notation
    ## outside the same exponent range as printf %g.
    var text: array[80, char]
    let n = formatImpl(x.significand, x.signExponent, cint(significantDigits), 0,
      cast[cstring](addr text[0]), cint(text.len))
    result = newString(int(n))
    for i in 0..<result.len: result[i] = text[i]

  proc formatFixed*(x: LongDouble, fractionDigits: range[0..64]): string =
    ## Always includes fractionDigits places for finite values.
    var text: array[5008, char]
    let n = formatImpl(x.significand, x.signExponent, cint(fractionDigits), 1,
      cast[cstring](addr text[0]), cint(text.len))
    result = newString(int(n))
    for i in 0..<result.len: result[i] = text[i]

  proc `$`*(x: LongDouble): string = x.formatDecimal()

  proc `+`*(a,b:LongDouble): LongDouble = evaluate(0,a,b)
  proc `-`*(a,b:LongDouble): LongDouble = evaluate(1,a,b)
  proc `*`*(a,b:LongDouble): LongDouble = evaluate(2,a,b)
  proc `/`*(a,b:LongDouble): LongDouble = evaluate(3,a,b)
  proc sqrt*(a:LongDouble): LongDouble = evaluate(4,a,default(LongDouble))
  proc floor*(a:LongDouble): LongDouble = evaluate(5,a,default(LongDouble))
  proc ceil*(a:LongDouble): LongDouble = evaluate(6,a,default(LongDouble))
  proc round*(a:LongDouble): LongDouble = evaluate(7,a,default(LongDouble))
  proc trunc*(a:LongDouble): LongDouble = evaluate(8,a,default(LongDouble))


  proc `+=`*(a: var LongDouble, b: LongDouble) = a = a+b
  proc `-=`*(a: var LongDouble, b: LongDouble) = a = a-b
  proc `*=`*(a: var LongDouble, b: LongDouble) = a = a*b
  proc `/=`*(a: var LongDouble, b: LongDouble) = a = a/b

  template `'ld`*(digits: static[string]): LongDouble = parseLongDouble(digits)
