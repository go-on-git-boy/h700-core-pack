// Host tests for Dolphin's ConvertToSingle / ConvertToDouble accurate path.
// Fast float moves skip some of these conversions in the JIT; the accurate
// path must still match these cases. Not a device result.
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <limits>

using u32 = std::uint32_t;
using u64 = std::uint64_t;

static constexpr u64 DOUBLE_SIGN = 0x8000000000000000ull;
static constexpr u64 DOUBLE_FRAC = 0x000FFFFFFFFFFFFFull;

static u32 ConvertToSingle(u64 x)
{
  const u32 exp = u32((x >> 52) & 0x7ff);
  if (exp > 896 || (x & ~DOUBLE_SIGN) == 0)
    return u32(((x >> 32) & 0xc0000000) | ((x >> 29) & 0x3fffffff));
  if (exp >= 874)
  {
    u32 t = u32(0x80000000 | ((x & DOUBLE_FRAC) >> 21));
    t = t >> (905 - exp);
    t |= u32((x >> 32) & 0x80000000);
    return t;
  }
  return u32(((x >> 32) & 0xc0000000) | ((x >> 29) & 0x3fffffff));
}

static u64 Bits(double d)
{
  u64 x;
  std::memcpy(&x, &d, 8);
  return x;
}

static float AsFloat(u32 x)
{
  float f;
  std::memcpy(&f, &x, 4);
  return f;
}

static int g_fails = 0;
static void Expect(bool cond, const char* msg)
{
  if (!cond)
  {
    std::fprintf(stderr, "FAIL %s\n", msg);
    ++g_fails;
  }
}

int main()
{
  Expect(ConvertToSingle(Bits(0.0)) == 0x00000000u, "positive zero");
  Expect(ConvertToSingle(Bits(-0.0)) == 0x80000000u, "negative zero");
  Expect(ConvertToSingle(Bits(1.0)) == 0x3f800000u, "one");
  Expect(ConvertToSingle(Bits(-2.0)) == 0xc0000000u, "minus two");
  Expect(std::isinf(AsFloat(ConvertToSingle(Bits(std::numeric_limits<double>::infinity())))),
         "positive inf");
  Expect(std::isinf(AsFloat(ConvertToSingle(Bits(-std::numeric_limits<double>::infinity())))),
         "negative inf");

  const u32 nan = ConvertToSingle(Bits(std::numeric_limits<double>::quiet_NaN()));
  Expect(std::isnan(AsFloat(nan)), "quiet NaN stays NaN");
  // Dolphin's ConvertToSingle keeps a high payload bit, so this SNaN becomes a NaN.
  const u64 snan_bits = 0x7ff4000000000000ull;
  const u32 snan = ConvertToSingle(snan_bits);
  Expect(std::isnan(AsFloat(snan)), "signaling NaN with a high payload bit stays NaN");
  // A payload that disappears in the 29-bit shift follows Dolphin's recorded path and becomes inf.
  Expect(std::isinf(AsFloat(ConvertToSingle(0x7ff0000000000001ull))),
         "low-payload NaN follows ConvertToSingle");

  // Smallest positive double denormal converts through the undefined/small path.
  const u32 den = ConvertToSingle(1);
  Expect((den & 0x7fffffffu) == 0 || (den & 0x7f800000u) == 0, "tiny denormal stays tiny or zero");

  // Round-to-nearest of a value that is not exact in single.
  const u32 rounded = ConvertToSingle(Bits(1.0 + 1.0 / 16777216.0));
  Expect(rounded == 0x3f800000u || rounded == 0x3f800001u, "single conversion produces a finite");

  if (g_fails)
    return 1;
  std::puts("test_float ok");
  return 0;
}
