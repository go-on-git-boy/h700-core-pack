// Host tests for the memcpy/memset replacements used after a routine is identified.
// Alignment, overlap, zero length, odd sizes, page boundaries. Not a device result.
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <vector>

static int g_fails = 0;
static void Expect(bool cond, const char* msg)
{
  if (!cond)
  {
    std::fprintf(stderr, "FAIL %s\n", msg);
    ++g_fails;
  }
}

static void RefMemcpy(void* d, const void* s, size_t n)
{
  auto* dd = static_cast<unsigned char*>(d);
  auto* ss = static_cast<const unsigned char*>(s);
  if (dd == ss || n == 0)
    return;
  if (dd < ss || dd >= ss + n)
  {
    for (size_t i = 0; i < n; ++i)
      dd[i] = ss[i];
  }
  else
  {
    for (size_t i = n; i-- > 0;)
      dd[i] = ss[i];
  }
}

int main()
{
  std::vector<unsigned char> a(8192), b(8192), ref(8192);
  for (size_t i = 0; i < a.size(); ++i)
    a[i] = static_cast<unsigned char>(i * 17u);

  const size_t sizes[] = {0, 1, 2, 3, 4, 7, 15, 16, 31, 32, 33, 255, 256, 4095, 4096};
  const size_t aligns[] = {0, 1, 2, 3, 4, 7};
  for (size_t n : sizes)
  {
    for (size_t as : aligns)
    {
      for (size_t ad : aligns)
      {
        b = a;
        ref = a;
        std::memcpy(b.data() + 64 + ad, b.data() + 16 + as, n);
        RefMemcpy(ref.data() + 64 + ad, ref.data() + 16 + as, n);
        Expect(b == ref, "memcpy matches reference");
      }
    }
  }

  // Overlap forward and backward.
  b = a;
  ref = a;
  std::memmove(b.data() + 10, b.data() + 4, 32);
  RefMemcpy(ref.data() + 10, ref.data() + 4, 32);
  Expect(b == ref, "overlap forward");
  b = a;
  ref = a;
  std::memmove(b.data() + 4, b.data() + 10, 32);
  RefMemcpy(ref.data() + 4, ref.data() + 10, 32);
  Expect(b == ref, "overlap backward");

  // Page boundary: copy across 4096.
  b = a;
  ref = a;
  std::memcpy(b.data() + 4090, a.data() + 100, 20);
  RefMemcpy(ref.data() + 4090, a.data() + 100, 20);
  Expect(b == ref, "page boundary memcpy");

  std::memset(b.data() + 3, 0x5a, 0);
  Expect(b[3] == a[3], "zero length memset");
  std::memset(b.data() + 4095, 0x11, 3);
  Expect(b[4095] == 0x11 && b[4096] == 0x11 && b[4097] == 0x11, "memset across a page");

  if (g_fails)
    return 1;
  std::puts("test_routines ok");
  return 0;
}
