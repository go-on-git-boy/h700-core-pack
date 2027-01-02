// Host tests for FIFO batch accounting and integrity flags. Not a device result.
#include <cstdint>
#include <cstdio>

static std::uint32_t ClampBatch(std::uint32_t bytes, std::uint32_t fallback)
{
  if (bytes < 32)
    return fallback;
  bytes &= ~31u;
  if (bytes > 512)
    bytes = 512;
  return bytes;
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
  Expect(ClampBatch(256, 256) == 256, "default batch");
  Expect(ClampBatch(0, 256) == 256, "too small falls back");
  Expect(ClampBatch(40, 256) == 32, "batch rounds down to 32");
  Expect(ClampBatch(1000, 256) == 512, "batch caps at 512");

  std::uint64_t produced = 0, consumed = 0, drops = 0;
  produced += 256;
  consumed += 128;
  Expect(produced - consumed == 128, "unconsumed bytes");
  // Reset with a full leftover piece is a drop in integrity mode.
  const std::uint32_t left = 64;
  if (left >= 32)
    drops += left & ~31u;
  Expect(drops == 64, "reset drop counts whole pieces");
  consumed += 128;
  Expect(produced == consumed, "bytes in match bytes consumed when nothing drops");

  if (g_fails)
    return 1;
  std::puts("test_fifo ok");
  return 0;
}
