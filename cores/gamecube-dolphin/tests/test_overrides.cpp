// Host tests for the PNGC override file and PurMark checksum scan.
// Not a device result.
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <map>
#include <string>

static std::map<std::string, std::string> Load(const char* path)
{
  std::map<std::string, std::string> out;
  std::ifstream in(path);
  std::string line;
  while (std::getline(in, line))
  {
    while (!line.empty() && (line.back() == '\r' || line.back() == ' '))
      line.pop_back();
    if (line.empty() || line[0] == '#')
      continue;
    auto eq = line.find('=');
    if (eq == std::string::npos)
      continue;
    std::string key = line.substr(0, eq);
    std::string val = line.substr(eq + 1);
    while (!key.empty() && key.back() == ' ')
      key.pop_back();
    while (!val.empty() && val.front() == ' ')
      val.erase(val.begin());
    if (val.size() >= 2 && val.front() == '"' && val.back() == '"')
      val = val.substr(1, val.size() - 2);
    out[key] = val;
  }
  return out;
}

static bool FindCheck(const std::uint8_t* ram, std::uint32_t size, char out[9])
{
  const char* label = "SAME RUN CHECK";
  const std::uint32_t n = 14;
  auto hex = [](char c) {
    return (c >= '0' && c <= '9') || (c >= 'A' && c <= 'F') || (c >= 'a' && c <= 'f');
  };
  for (std::uint32_t i = 0; i + n + 8 < size; ++i)
  {
    if (std::memcmp(ram + i, label, n) != 0)
      continue;
    std::uint32_t j = i + n;
    while (j < size && !hex(static_cast<char>(ram[j])))
      ++j;
    if (j + 8 > size)
      continue;
    for (int k = 0; k < 8; ++k)
    {
      char c = static_cast<char>(ram[j + k]);
      if (!hex(c))
        return false;
      out[k] = (c >= 'a' && c <= 'f') ? static_cast<char>(c - 'a' + 'A') : c;
    }
    out[8] = 0;
    return true;
  }
  return false;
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
  const char* path = "/tmp/pngc-override-test.cfg";
  {
    std::ofstream out(path);
    out << "# comment\n";
    out << "dolphin_reorder_code=enabled\n";
    out << "dolphin_thread_places = \"game\"\n";
    out << "dolphin_fast_float_moves=disabled\n";
  }
  auto m = Load(path);
  Expect(m["dolphin_reorder_code"] == "enabled", "reorder override");
  Expect(m["dolphin_thread_places"] == "game", "quoted places override");
  Expect(m["dolphin_fast_float_moves"] == "disabled", "fast float override");

  std::uint8_t ram[128] = {};
  std::memcpy(ram + 8, "SAME RUN CHECK\nDF72F8B4", 23);
  char got[9] = {};
  Expect(FindCheck(ram, sizeof ram, got), "checksum found");
  Expect(std::strcmp(got, "DF72F8B4") == 0, "checksum value");

  std::memset(ram, 0, sizeof ram);
  std::memcpy(ram, "SAME RUN CHECK", 14);
  Expect(!FindCheck(ram, sizeof ram, got), "label without digits is not a checksum");

  if (g_fails)
    return 1;
  std::puts("test_overrides ok");
  return 0;
}
