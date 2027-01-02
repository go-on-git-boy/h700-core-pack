/* Side-by-side check of the ARM64 sequences the fast float-move path emits
 * (FCVT, FCVTN, FCVTL) against Dolphin's accurate ConvertToSingle /
 * ConvertToDouble. Divergences are reported. The process fails only if the
 * harness itself cannot run. Not a device result.
 */
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef uint32_t u32;
typedef uint64_t u64;

static const u64 DOUBLE_SIGN = 0x8000000000000000ull;
static const u64 DOUBLE_FRAC = 0x000FFFFFFFFFFFFFull;

static u32 ConvertToSingle(u64 x)
{
  const u32 exp = (u32)((x >> 52) & 0x7ff);
  if (exp > 896 || (x & ~DOUBLE_SIGN) == 0)
    return (u32)(((x >> 32) & 0xc0000000) | ((x >> 29) & 0x3fffffff));
  if (exp >= 874)
  {
    u32 t = (u32)(0x80000000 | ((x & DOUBLE_FRAC) >> 21));
    t = t >> (905 - exp);
    t |= (u32)((x >> 32) & 0x80000000);
    return t;
  }
  return (u32)(((x >> 32) & 0xc0000000) | ((x >> 29) & 0x3fffffff));
}

static u64 ConvertToDouble(u32 value)
{
  u64 x = value;
  u64 exp = (x >> 23) & 0xff;
  u64 frac = x & 0x007fffff;
  if (exp > 0 && exp < 255)
  {
    u64 y = !(exp >> 7);
    u64 z = y << 61 | y << 60 | y << 59;
    return ((x & 0xc0000000) << 32) | z | ((x & 0x3fffffff) << 29);
  }
  if (exp == 0 && frac != 0)
  {
    exp = 1023 - 126;
    do
    {
      frac <<= 1;
      exp -= 1;
    } while ((frac & 0x00800000) == 0);
    return ((x & 0x80000000) << 32) | (exp << 52) | ((frac & 0x007fffff) << 29);
  }
  {
    u64 y = exp >> 7;
    u64 z = y << 61 | y << 60 | y << 59;
    return ((x & 0xc0000000) << 32) | z | ((x & 0x3fffffff) << 29);
  }
}

#if defined(__aarch64__)
static u64 read_fpcr(void)
{
  u64 v;
  __asm__ volatile("mrs %0, fpcr" : "=r"(v));
  return v;
}
static void write_fpcr(u64 v)
{
  __asm__ volatile("msr fpcr, %0" : : "r"(v));
}

/* The emitter's ConvertDoubleToSingleLower: FCVT Sd, Dn. */
static u32 fast_d2s(u64 bits)
{
  u32 out;
  __asm__ volatile("fmov d0, %1\n"
                   "fcvt s0, d0\n"
                   "fmov %w0, s0\n"
                   : "=r"(out)
                   : "r"(bits)
                   : "v0");
  return out;
}

/* ConvertSingleToDoubleLower: FCVT Dd, Sn. */
static u64 fast_s2d(u32 bits)
{
  u64 out;
  __asm__ volatile("fmov s0, %w1\n"
                   "fcvt d0, s0\n"
                   "fmov %0, d0\n"
                   : "=r"(out)
                   : "r"(bits)
                   : "v0");
  return out;
}

/* ConvertDoubleToSinglePair: FCVTN Vd.2S, Vn.2D. Input is ps0 in the low half. */
static void fast_pair_d2s(u64 ps0, u64 ps1, u32* out0, u32* out1)
{
  u64 packed;
  __asm__ volatile("ins v0.d[0], %1\n"
                   "ins v0.d[1], %2\n"
                   "fcvtn v0.2s, v0.2d\n"
                   "fmov %0, d0\n"
                   : "=r"(packed)
                   : "r"(ps0), "r"(ps1)
                   : "v0");
  *out0 = (u32)packed;
  *out1 = (u32)(packed >> 32);
}

/* ConvertSingleToDoublePair: FCVTL Vd.2D, Vn.2S. */
static void fast_pair_s2d(u32 s0, u32 s1, u64* out0, u64* out1)
{
  u64 packed = (u64)s0 | ((u64)s1 << 32);
  __asm__ volatile("fmov d0, %2\n"
                   "fcvtl v0.2d, v0.2s\n"
                   "umov %0, v0.d[0]\n"
                   "umov %1, v0.d[1]\n"
                   : "=r"(*out0), "=r"(*out1)
                   : "r"(packed)
                   : "v0");
}
#else
#error "test_fast_float_arm64.c must be built for aarch64 so it executes the emitted sequences"
#endif

static int g_div = 0;
static int g_cases = 0;

static void note_d2s(const char* name, u64 in, u32 rmode, int fz)
{
  const u32 accurate = ConvertToSingle(in);
  const u32 fast = fast_d2s(in);
  g_cases++;
  if (accurate != fast)
  {
    g_div++;
    printf("DIVERGE d2s %s rmode=%u fz=%d in=%016llx accurate=%08x fast=%08x\n", name, rmode, fz,
           (unsigned long long)in, accurate, fast);
  }
}

static void note_s2d(const char* name, u32 in, u32 rmode, int fz)
{
  const u64 accurate = ConvertToDouble(in);
  const u64 fast = fast_s2d(in);
  g_cases++;
  if (accurate != fast)
  {
    g_div++;
    printf("DIVERGE s2d %s rmode=%u fz=%d in=%08x accurate=%016llx fast=%016llx\n", name, rmode, fz,
           in, (unsigned long long)accurate, (unsigned long long)fast);
  }
}

int main(void)
{
  static const struct
  {
    const char* name;
    u64 bits;
  } doubles[] = {
      {"+0", 0x0000000000000000ull},
      {"-0", 0x8000000000000000ull},
      {"1", 0x3ff0000000000000ull},
      {"-2", 0xc000000000000000ull},
      {"+inf", 0x7ff0000000000000ull},
      {"-inf", 0xfff0000000000000ull},
      {"qnan", 0x7ff8000000000001ull},
      {"snan-high", 0x7ff4000000000000ull},
      {"snan-low", 0x7ff0000000000001ull},
      {"nan-payload", 0x7ff8123456789abcull},
      {"double-denorm-min", 0x0000000000000001ull},
      {"double-denorm", 0x0008000000000000ull},
      {"single-denorm-as-double", 0x36a0000000000000ull},
      {"just-below-single-min", 0x3690000000000000ull},
      {"round-halfway", 0x3ff0000010000000ull},
      {"round-up-candidate", 0x3ff0000000000001ull},
      {"max-single", 0x47efffffe0000000ull},
      {"overflow", 0x47f0000000000000ull},
  };
  static const struct
  {
    const char* name;
    u32 bits;
  } singles[] = {
      {"+0", 0x00000000u},
      {"-0", 0x80000000u},
      {"1", 0x3f800000u},
      {"+inf", 0x7f800000u},
      {"-inf", 0xff800000u},
      {"qnan", 0x7fc00001u},
      {"snan", 0x7f800001u},
      {"nan-payload", 0x7fc12345u},
      {"denorm-min", 0x00000001u},
      {"denorm", 0x00400000u},
      {"max", 0x7f7fffffu},
  };

  const u64 saved = read_fpcr();
  /* FPCR.RMode is bits 23:22. FPCR.FZ is bit 24. */
  for (u32 rmode = 0; rmode < 4; rmode++)
  {
    for (int fz = 0; fz < 2; fz++)
    {
      u64 fpcr = saved;
      fpcr &= ~((3ull << 22) | (1ull << 24));
      fpcr |= ((u64)rmode << 22) | ((u64)fz << 24);
      write_fpcr(fpcr);
      for (unsigned i = 0; i < sizeof(doubles) / sizeof(doubles[0]); i++)
        note_d2s(doubles[i].name, doubles[i].bits, rmode, fz);
      for (unsigned i = 0; i < sizeof(singles) / sizeof(singles[0]); i++)
        note_s2d(singles[i].name, singles[i].bits, rmode, fz);

      u32 p0, p1;
      fast_pair_d2s(doubles[6].bits, doubles[10].bits, &p0, &p1);
      g_cases += 2;
      if (p0 != ConvertToSingle(doubles[6].bits))
      {
        g_div++;
        printf("DIVERGE fcvtn ps0 rmode=%u fz=%d accurate=%08x fast=%08x\n", rmode, fz,
               ConvertToSingle(doubles[6].bits), p0);
      }
      if (p1 != ConvertToSingle(doubles[10].bits))
      {
        g_div++;
        printf("DIVERGE fcvtn ps1 rmode=%u fz=%d accurate=%08x fast=%08x\n", rmode, fz,
               ConvertToSingle(doubles[10].bits), p1);
      }
      u64 d0, d1;
      fast_pair_s2d(singles[5].bits, singles[7].bits, &d0, &d1);
      g_cases += 2;
      if (d0 != ConvertToDouble(singles[5].bits))
      {
        g_div++;
        printf("DIVERGE fcvtl ps0 rmode=%u fz=%d accurate=%016llx fast=%016llx\n", rmode, fz,
               (unsigned long long)ConvertToDouble(singles[5].bits), (unsigned long long)d0);
      }
      if (d1 != ConvertToDouble(singles[7].bits))
      {
        g_div++;
        printf("DIVERGE fcvtl ps1 rmode=%u fz=%d accurate=%016llx fast=%016llx\n", rmode, fz,
               (unsigned long long)ConvertToDouble(singles[7].bits), (unsigned long long)d1);
      }
    }
  }
  write_fpcr(saved);
  printf("fast-float cases %d divergences %d\n", g_cases, g_div);
  printf("FPSCR.NI maps to FPCR.FZ on this path; accurate ConvertToSingle/ConvertToDouble ignore both.\n");
  return 0;
}
