when not declared NACL10_TARGET2_CANDIDATE:
  const NACL10_TARGET2_CANDIDATE = true
  import atcoder/modint
  const nacl012SimdTarget = defined(cpp) and not defined(nacl010ForceScalar) and
    ((defined(linux) and defined(amd64)) or (defined(macosx) and defined(arm64)))
  when nacl012SimdTarget:
    {.emit: """
#include <cstdint>
#include <cstddef>
#if defined(__x86_64__) && !defined(_MSC_VER) && (defined(__GNUC__) || defined(__clang__))
#define NACL10_X86
#include <immintrin.h>
#include <cpuid.h>
#elif defined(__aarch64__) && defined(__ARM_NEON) && (defined(__APPLE__) || defined(__linux__))
#define NACL10_NEON
#include <arm_neon.h>
#ifdef __linux__
#include <sys/auxv.h>
#include <asm/hwcap.h>
#endif
#endif
#if defined(NACL10_X86) || defined(NACL10_NEON)
#include <memory>
#include <new>
#include <chrono>

namespace nacl09 {
using U=uint32_t;
using W=uint64_t;
constexpr U P=998244353, D=2*P, inverse=998244351u, r2=932051910u;
static_assert(U(P*inverse)==U(0xffffffff));
static_assert(r2==((W(1)<<32)%P)*((W(1)<<32)%P)%P);

static inline U red(W product) {
  return U((product+W(U(product)*inverse)*P)>>32);
}
static inline U mul(U a,U b) {return red(W(a)*b);}
static inline U canon(U a) {return a>=P?a-P:a;}
static inline U add(U a,U b) {const U s=a+b;return s>=D?s-D:s;}
static inline U sub(U a,U b) {return add(a,D-b);}
static U power(U a,U e) {
  U r=1;
  while(e){if(e&1)r=W(r)*a%P;a=W(a)*a%P;e>>=1;}
  return r;
}
#ifdef NACL10_X86
#define NACL10_TARGET __attribute__((target("avx2")))
NACL10_TARGET static inline __m256i vec_add(__m256i a,__m256i b) {
  const auto d=_mm256_set1_epi32(D);
  const auto z=_mm256_sub_epi32(_mm256_add_epi32(a,b),d);
  return _mm256_add_epi32(z,_mm256_and_si256(_mm256_srai_epi32(z,31),d));
}
NACL10_TARGET static inline __m256i vec_sub(__m256i a,__m256i b) {
  const auto d=_mm256_set1_epi32(D);
  const auto z=_mm256_sub_epi32(a,b);
  return _mm256_add_epi32(z,_mm256_and_si256(_mm256_srai_epi32(z,31),d));
}
NACL10_TARGET static inline __m256i montEven(__m256i a,__m256i b) {
  const auto ab=_mm256_mul_epu32(a,b);
  const auto correction=_mm256_mul_epu32(ab,_mm256_set1_epi32(inverse));
  const auto mp=_mm256_mul_epu32(correction,_mm256_set1_epi32(P));
  return _mm256_srli_epi64(_mm256_add_epi64(ab,mp),32);
}
NACL10_TARGET static inline __m256i vec_mul(__m256i a,__m256i b) {
  const auto even=montEven(a,b);
  const auto odd=montEven(_mm256_srli_epi64(a,32),_mm256_srli_epi64(b,32));
  return _mm256_or_si256(even,_mm256_slli_epi64(odd,32));
}

using Vec=__m256i;
constexpr size_t lanes=8;
NACL10_TARGET static inline Vec load_vec(const U* p) {
  return _mm256_loadu_si256(reinterpret_cast<const Vec*>(p));
}
NACL10_TARGET static inline void store_vec(U* p,Vec v) {
  _mm256_storeu_si256(reinterpret_cast<Vec*>(p),v);
}
#else
#define NACL10_TARGET
using Vec=uint32x4_t;
constexpr size_t lanes=4;
static inline Vec load_vec(const U* p) { return vld1q_u32(p); }
static inline void store_vec(U* p,Vec v) { vst1q_u32(p,v); }
static inline Vec vec_add(Vec a,Vec b) {
  const Vec limit=vdupq_n_u32(D);
  const Vec sum=vaddq_u32(a,b);
  return vsubq_u32(sum,vandq_u32(vcgeq_u32(sum,limit),limit));
}
static inline Vec vec_sub(Vec a,Vec b) {
  return vaddq_u32(vsubq_u32(a,b),vandq_u32(vcltq_u32(a,b),vdupq_n_u32(D)));
}
static inline Vec vec_mul(Vec a,Vec b) {
  const auto low=vmull_u32(vget_low_u32(a),vget_low_u32(b));
  const auto high=vmull_high_u32(a,b);
  const Vec words=vcombine_u32(vmovn_u64(low),vmovn_u64(high));
  const Vec q=vmulq_n_u32(words,inverse);
  const auto corrected_low=vmlal_n_u32(low,vget_low_u32(q),P);
  const auto corrected_high=vmlal_high_n_u32(high,q,P);
  return vshrn_high_n_u64(vshrn_n_u64(corrected_low,32),corrected_high,32);
}
#endif


struct Roots {
  size_t size=0;
  std::unique_ptr<U[]> forward, reverse;
  bool prepare(size_t n) {
    if(size==n)return true;
    std::unique_ptr<U[]> f(new(std::nothrow) U[n]),r(new(std::nothrow) U[n]);
    if(!f || !r)return false;
    for(size_t half=1;half<n;half*=2){
      const U exponent=(P-1)/(2*half);
      const U fw=mul(power(3,exponent),r2);
      const U rw=mul(power(3,P-1-exponent),r2);
      U a=mul(1,r2),b=a;
      for(size_t j=0;j<half;++j){
        f[half+j]=a;
        r[half+j]=b;
        a=mul(a,fw);b=mul(b,rw);
      }
    }
    forward=std::move(f);reverse=std::move(r);size=n;
    return true;
  }
};
static thread_local Roots roots;
template<bool backward>
NACL10_TARGET static void butterfly_impl(U* a,size_t n,const U* table) {
  for(size_t half=backward?1:n/2;half>0 && half<n;half=backward?half*2:half/2){
    for(size_t base=0;base<n;base+=2*half){
      U *left=a+base,*right=left+half;
      size_t j=0;
      for(;j+lanes<=half;j+=lanes){
        const Vec l=load_vec(left+j),r=load_vec(right+j),w=load_vec(table+half+j);
        const Vec t=backward?vec_mul(r,w):r;
        const Vec low=vec_add(l,t),high=vec_sub(l,t);
        store_vec(left+j,low);
        store_vec(right+j,backward?high:vec_mul(high,w));
      }
      for(;j<half;++j){
        const U l=left[j],r=right[j],w=table[half+j];
        const U t=backward?mul(r,w):r;
        left[j]=add(l,t);
        const U high=sub(l,t);
        right[j]=backward?high:mul(high,w);
      }
    }
  }
}
static void butterfly(U* a,size_t n,const U* table,bool backward) {
  if(backward)butterfly_impl<true>(a,n,table);
  else butterfly_impl<false>(a,n,table);
}
NACL10_TARGET static void pointwise(U* a,const U* b,size_t n) {
  size_t i=0;
  for(;i+lanes<=n;i+=lanes) store_vec(a+i,vec_mul(load_vec(a+i),load_vec(b+i)));
  for(;i<n;++i) a[i]=mul(a[i],b[i]);
}
struct Profile {W roots,allocate,encode,forward,pointwise,inverse,decode;};
using Clock=std::chrono::steady_clock;
static bool available() {
#ifdef NACL10_X86
  static const bool enabled=[] {
    unsigned eax, ebx, ecx, edx;
    if(!__get_cpuid(1,&eax,&ebx,&ecx,&edx))return false;
    constexpr unsigned requirement=(1u<<26)|(1u<<27)|(1u<<28);
    if((ecx&requirement)!=requirement)return false;
    if(!__get_cpuid_count(7,0,&eax,&ebx,&ecx,&edx) || (ebx&(1u<<5))==0)return false;
    // XGETBV is only legal after CPUID reports OSXSAVE.
    asm volatile("xgetbv" : "=a"(eax), "=d"(edx) : "c"(0));
    return (eax&6u)==6u; // Both XMM and YMM state must be enabled.
  }();
  return enabled;
#elif defined(__linux__)
  return (getauxval(AT_HWCAP) & HWCAP_ASIMD) != 0;
#else
  return true;
#endif
}
static bool run(const U* a,size_t n,const U* b,size_t m,U* out,Profile* profile) {
  constexpr size_t limit=size_t(1)<<23;
  if(n<41 || m<41 || n>limit || m>limit || n+m-1>limit || !available())return false;
  const size_t d=n+m-1;
  size_t z=1;
  while(z<d)z*=2;
  Clock::time_point last;
  if(profile)last=Clock::now();
  auto log=[&](W Profile::*item){
    if(profile){
      const auto now=Clock::now();
      profile->*item=std::chrono::duration_cast<std::chrono::nanoseconds>(now-last).count();
      last=now;
    }
  };
  if(!roots.prepare(z))return false;
  log(&Profile::roots);
  std::unique_ptr<U[]> left(new(std::nothrow) U[z]),right(new(std::nothrow) U[z]);
  if(!left || !right)return false;
  log(&Profile::allocate);
  for(size_t i=0;i<n;++i)left[i]=mul(a[i],r2);
  for(size_t i=n;i<z;++i)left[i]=0;
  for(size_t i=0;i<m;++i)right[i]=mul(b[i],r2);
  for(size_t i=m;i<z;++i)right[i]=0;
  log(&Profile::encode);
  butterfly(left.get(),z,roots.forward.get(),false);
  butterfly(right.get(),z,roots.forward.get(),false);
  log(&Profile::forward);
  pointwise(left.get(),right.get(),z);
  log(&Profile::pointwise);
  butterfly(left.get(),z,roots.reverse.get(),true);
  log(&Profile::inverse);
  const U inverse_len=power(U(z),P-2);
  for(size_t i=0;i<d;++i)out[i]=canon(mul(left[i],inverse_len));
  log(&Profile::decode);
  return true;
}
#undef NACL10_TARGET
}
#undef NACL10_X86
#undef NACL10_NEON
static int nacl10_has_simd(){return nacl09::available();}
static int nacl09_transform(uint32_t *coefficients,size_t n,int backward){
  using namespace nacl09;
  if(n<128 || n>(size_t(1)<<23) || (n&(n-1)) || !available() || !roots.prepare(n))return 0;
  // Conversion changes the representation only in the caller-owned scratch.
  for(size_t i=0;i<n;++i)coefficients[i]=mul(coefficients[i],r2);
  butterfly(coefficients,n,backward?roots.reverse.get():roots.forward.get(),backward!=0);
  for(size_t i=0;i<n;++i)coefficients[i]=canon(red(coefficients[i]));
  return 1;
}
static int nacl09_convolution(const uint32_t *a,size_t n,const uint32_t *b,size_t m,uint32_t *out){
  return nacl09::run(a,n,b,m,out,nullptr);
}
#else
static int nacl10_has_simd(){return 0;}
static int nacl09_transform(uint32_t *,size_t,int){return 0;}
static int nacl09_convolution(const uint32_t *,size_t,const uint32_t *,size_t,uint32_t *){return 0;}
#endif
    """.}
    proc hasSimd(): cint {.importc: "nacl10_has_simd", nodecl.}
    proc runTransform(a: ptr uint32; n: csize_t; inverse: cint): cint
      {.importc: "nacl09_transform", nodecl.}
  proc tryMontgomeryTransform*(a: var seq[StaticModInt[998244353]]; inverse: static bool): bool =
    when nacl012SimdTarget:
      if a.len < 128 or a.len > (1 shl 23) or (a.len and (a.len - 1)) != 0:
        return false
      if hasSimd() == 0: return false
      var raw = newSeq[uint32](a.len)
      for i,x in a: raw[i] = uint32(x.val)
      if runTransform(addr raw[0], csize_t(raw.len), cint(ord(inverse))) == 0:
        return false
      for i,x in raw: a[i] = StaticModInt[998244353].raw(x)
      return true
    else:
      return false
