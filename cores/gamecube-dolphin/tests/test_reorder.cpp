// Host tests for ARM64 reorder safeguards. Not a device result.
#include "Core/PowerPC/JitArm64/H700Reorder.h"

#include <cstdio>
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

int main()
{
  // nop
  const u32 nop = 0xd503201f;
  // dmb ish
  const u32 dmb = 0xd5033bbf;
  // ldr x0, [x1]
  const u32 ldr = 0xf9400020;
  // str x0, [x1]
  const u32 str = 0xf9000020;
  // add x0, x0, #1
  const u32 add = 0x91000400;
  // ret
  const u32 ret = 0xd65f03c0;
  // svc
  const u32 svc = 0xd4000001;

  Expect(H700Reorder::InstructionPinned(dmb), "dmb stays pinned");
  Expect(H700Reorder::InstructionPinned(ret), "ret stays pinned");
  Expect(H700Reorder::InstructionHasSideEffect(svc), "svc is a side effect");
  Expect(H700Reorder::InstructionIsMemory(ldr), "ldr is memory");
  Expect(H700Reorder::InstructionIsMemory(str), "str is memory");
  Expect(!H700Reorder::InstructionIsMemory(add), "add is not memory");

  u32 code[] = {add, ldr, add, str, dmb, add, ret};
  const size_t n = sizeof(code) / sizeof(code[0]);
  std::vector<u32> before(code, code + n);
  std::vector<std::pair<size_t, size_t>> fixed;
  H700Reorder::Reorder(code, n, nullptr, 0, fixed);
  Expect(H700Reorder::SafeguardsHold(before.data(), code, n, fixed),
         "reorder keeps memory order, pinned words, and side effects");
  Expect(code[4] == dmb, "dmb stays at its index");
  Expect(code[6] == ret, "ret stays at its index");

  // Off path: caller simply does not call Reorder. SafeguardsHold of identical
  // buffers must succeed.
  Expect(H700Reorder::SafeguardsHold(before.data(), before.data(), n, fixed),
         "unchanged code holds the safeguards");

  if (g_fails)
    return 1;
  std::puts("test_reorder ok");
  return 0;
}
