/* Headless libretro host for the PNGC cores.
 * Loads a core, boots a DOL, runs N frames, writes frame hashes, and exits.
 * The core writes SAME RUN CHECK to PNGC_CHECKSUM_OUT and stats to PNGC_OPT_OUT.
 *
 *   pngc_emu_host CORE.so ROM OUTDIR FRAMES [SYSTEM_DIR]
 *
 * GLES is started with EGL. A Vulkan frontend context is not provided, so the
 * Vulkan core takes its GLES bridge or falls back to GLES.
 */
#include <dlfcn.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <time.h>

typedef unsigned u32;
typedef struct {
  u32 bw, bh, mw, mh;
  float aspect;
} Geo;
typedef struct {
  double fps, rate;
} Tim;
typedef struct {
  Geo g;
  Tim t;
} Av;
typedef struct {
  const char *name, *version, *ext;
  bool full, block;
} Info;
typedef struct {
  const char *path;
  const void *data;
  size_t size;
  const char *meta;
} Game;
typedef struct {
  const char *key, *value;
} Var;
typedef void (*Log)(int, const char *, ...);
typedef struct {
  Log log;
} LogCb;
static void host_log(int level, const char *fmt, ...) {
  (void)level;
  va_list ap;
  va_start(ap, fmt);
  vfprintf(stderr, fmt, ap);
  va_end(ap);
}
typedef struct {
  int type;
  void (*reset)(void);
  uintptr_t (*fbo)(void);
  void *(*proc)(const char *);
  bool depth, stencil, bottom_left;
  unsigned major, minor;
  bool cache;
  void (*destroy)(void);
  bool debug;
} Hw;

static const char *sys = ".";
static int quit;
static Hw hw;
static int use_hw;
static unsigned hfbo;
static void *(*egl_proc)(const char *);
static struct {
  char k[96], v[160];
} defs[512];
static int ndefs;
static const char *forced_backend;
static FILE *hash_file;
static unsigned frames;
static unsigned last_w, last_h;
static uint64_t last_hash;

static void *gl_(const char *n) {
  void *p = egl_proc ? egl_proc(n) : NULL;
  if (!p) {
    fprintf(stderr, "pngc_emu_host: missing %s\n", n);
    exit(2);
  }
  return p;
}
static uintptr_t get_fbo(void) { return hfbo; }
static void *gles_lib;
static void *get_proc(const char *n) {
  void *p = egl_proc ? egl_proc(n) : NULL;
  if (!p && gles_lib)
    p = dlsym(gles_lib, n);
  return p;
}

static uint64_t fnv(const unsigned char *p, size_t n) {
  uint64_t h = 1469598103934665603ull;
  for (size_t i = 0; i < n; i++) {
    h ^= p[i];
    h *= 1099511628211ull;
  }
  return h;
}

static int hw_start(int W, int H) {
  void *l = dlopen("libEGL.so.1", RTLD_NOW | RTLD_GLOBAL);
  if (!l)
    l = dlopen("libEGL.so", RTLD_NOW | RTLD_GLOBAL);
  if (!l) {
    fprintf(stderr, "pngc_emu_host: no libEGL\n");
    return 0;
  }
  egl_proc = dlsym(l, "eglGetProcAddress");
  gles_lib = dlopen("libGLESv2.so.2", RTLD_NOW | RTLD_GLOBAL);
  if (!gles_lib)
    gles_lib = dlopen("libGLESv2.so", RTLD_NOW | RTLD_GLOBAL);
  void *(*get_display)(void *) = (void *)dlsym(l, "eglGetDisplay");
  void *(*platform)(unsigned, void *, const intptr_t *) = (void *)dlsym(l, "eglGetPlatformDisplay");
  unsigned (*init)(void *, int *, int *) = (void *)dlsym(l, "eglInitialize");
  unsigned (*bind)(unsigned) = (void *)dlsym(l, "eglBindAPI");
  unsigned (*choose)(void *, const int *, void **, int, int *) = (void *)dlsym(l, "eglChooseConfig");
  void *(*create)(void *, void *, void *, const int *) = (void *)dlsym(l, "eglCreateContext");
  unsigned (*current)(void *, void *, void *, void *) = (void *)dlsym(l, "eglMakeCurrent");
  void *(*pb)(void *, void *, const int *) = (void *)dlsym(l, "eglCreatePbufferSurface");
  int a, b, n = 0;
  void *d = NULL;
  if (platform)
    d = platform(0x31DD, 0, 0); /* EGL_PLATFORM_SURFACELESS_MESA */
  if (d && d != (void *)0 && init(d, &a, &b)) {
    /* surfaceless display is usable */
  } else if (get_display) {
    d = get_display((void *)0);
    if (!d || d == (void *)0 || !init(d, &a, &b))
      return 0;
  } else {
    return 0;
  }
  if (!bind(0x30A0)) {
    fprintf(stderr, "pngc_emu_host: eglBindAPI failed\n");
    return 0;
  }
  int want[] = {0x3040, 0x40, 0x3033, 0, 0x3024, 8, 0x3023, 8, 0x3022, 8, 0x3021, 8, 0x3038};
  void *cf = 0;
  if (!choose(d, want, &cf, 1, &n) || !n) {
    fprintf(stderr, "pngc_emu_host: eglChooseConfig failed n=%d\n", n);
    return 0;
  }
  int core[] = {0x3098, 3, 0x30FB, 0, 0x3038};
  void *c = create(d, cf, 0, core);
  int pbattr[] = {0x3057, W, 0x3056, H, 0x3038};
  void *surf = pb ? pb(d, cf, pbattr) : 0;
  if (!c || !current(d, surf, surf, c)) {
    fprintf(stderr, "pngc_emu_host: context or pbuffer failed context=%p surface=%p\n", c, surf);
    return 0;
  }
  void (*gen_f)(int, unsigned *) = gl_("glGenFramebuffers");
  void (*gen_r)(int, unsigned *) = gl_("glGenRenderbuffers");
  void (*bind_f)(unsigned, unsigned) = gl_("glBindFramebuffer");
  void (*bind_r)(unsigned, unsigned) = gl_("glBindRenderbuffer");
  void (*store)(unsigned, unsigned, int, int) = gl_("glRenderbufferStorage");
  void (*attach)(unsigned, unsigned, unsigned, unsigned) = gl_("glFramebufferRenderbuffer");
  unsigned r[2];
  gen_f(1, &hfbo);
  gen_r(2, r);
  bind_f(0x8D40, hfbo);
  bind_r(0x8D41, r[0]);
  store(0x8D41, 0x8058, W, H);
  attach(0x8D40, 0x8CE0, 0x8D41, r[0]);
  bind_r(0x8D41, r[1]);
  store(0x8D41, 0x88F0, W, H);
  attach(0x8D40, 0x821A, 0x8D41, r[1]);
  last_w = (unsigned)W;
  last_h = (unsigned)H;
  return 1;
}

static bool env(u32 c, void *d) {
  switch (c & 0xffff) {
  case 7:
    quit = 1;
    return true;
  case 14: {
    Hw *h = d;
    /* GLES contexts only. Desktop GL and Vulkan are refused, so the Vulkan core uses its GLES bridge. */
    if (h->type == 2 || h->type == 4 || h->type == 5) {
      h->fbo = get_fbo;
      h->proc = get_proc;
      hw = *h;
      use_hw = 1;
      return true;
    }
    return false;
  }
  case 3:
    *(bool *)d = true;
    return true;
  case 9:
  case 30:
  case 31:
    *(const char **)d = sys;
    return true;
  case 15: {
    Var *v = d;
    v->value = NULL;
    if (forced_backend && v->key && !strcmp(v->key, "dolphin_gfx_backend")) {
      v->value = forced_backend;
      return true;
    }
    for (int i = 0; i < ndefs; i++)
      if (!strcmp(defs[i].k, v->key)) {
        v->value = defs[i].v;
        return true;
      }
    return false;
  }
  case 16:
    for (const Var *v = d; v && v->key && v->value && ndefs < 512; v++) {
      const char *a = strstr(v->value, "; ");
      if (!a)
        continue;
      a += 2;
      snprintf(defs[ndefs].k, 96, "%s", v->key);
      snprintf(defs[ndefs].v, 160, "%.*s", (int)strcspn(a, "|"), a);
      ndefs++;
    }
    return true;
  case 17:
    *(bool *)d = false;
    return true;
  case 27: {
    LogCb *cb = d;
    cb->log = host_log;
    return true;
  }
  default:
    return false;
  }
}

static void video(const void *p, u32 w, u32 h, size_t pitch) {
  frames++;
  last_w = w;
  last_h = h;
  if (use_hw && w && h) {
    void (*bind_f)(unsigned, unsigned) = gl_("glBindFramebuffer");
    void (*read)(int, int, int, int, unsigned, unsigned, void *) = gl_("glReadPixels");
    size_t n = (size_t)w * h * 4;
    unsigned char *px = malloc(n);
    if (px) {
      bind_f(0x8D40, hfbo);
      read(0, 0, (int)w, (int)h, 0x1908, 0x1401, px);
      last_hash = fnv(px, n);
      free(px);
    }
  } else if (p && p != (const void *)(uintptr_t)-1 && w && h) {
    last_hash = fnv(p, (size_t)h * (pitch ? pitch : w * 2));
  } else {
    last_hash = 0;
  }
  if (hash_file) {
    fprintf(hash_file, "%u %08x%08x %ux%u\n", frames, (unsigned)(last_hash >> 32),
            (unsigned)last_hash, w, h);
    fflush(hash_file);
  }
  (void)pitch;
}
static size_t many(const int16_t *d, size_t n) {
  (void)d;
  return n;
}
static void single(int16_t l, int16_t r) {
  (void)l;
  (void)r;
}
static void poll(void) {}
static int16_t state(u32 a, u32 b, u32 c, u32 d) {
  (void)a;
  (void)b;
  (void)c;
  (void)d;
  return 0;
}

static int read_checksum(char *out, size_t n) {
  const char *path = getenv("PNGC_CHECKSUM_OUT");
  if (!path || !path[0])
    return 0;
  FILE *f = fopen(path, "r");
  if (!f)
    return 0;
  int ok = fgets(out, (int)n, f) != NULL;
  fclose(f);
  if (ok) {
    size_t len = strlen(out);
    while (len && (out[len - 1] == '\n' || out[len - 1] == '\r'))
      out[--len] = 0;
  }
  return ok && out[0];
}

int main(int c, char **v) {
  if (c < 5) {
    fprintf(stderr, "pngc_emu_host CORE.so ROM OUTDIR FRAMES [SYSTEM_DIR]\n");
    return 2;
  }
  if (c > 5)
    sys = v[5];
  const char *outdir = v[3];
  int limit = atoi(v[4]);
  if (limit < 1)
    limit = 120;
  forced_backend = getenv("PNGC_EMU_BACKEND");
  int timeout = 180;
  if (getenv("PNGC_EMU_TIMEOUT") && atoi(getenv("PNGC_EMU_TIMEOUT")) > 0)
    timeout = atoi(getenv("PNGC_EMU_TIMEOUT"));
  char path[512];
  snprintf(path, sizeof path, "%s/frame-hashes.txt", outdir);
  hash_file = fopen(path, "w");

  void *so = dlopen(v[1], RTLD_NOW);
  if (!so) {
    fprintf(stderr, "%s\n", dlerror());
    return 2;
  }
#define F(r, n, ...)                                                                               \
  r (*n)(__VA_ARGS__) = dlsym(so, "retro_" #n);                                                    \
  if (!n)                                                                                          \
  return 2
  F(void, set_environment, void *);
  F(void, set_video_refresh, void *);
  F(void, set_audio_sample, void *);
  F(void, set_audio_sample_batch, void *);
  F(void, set_input_poll, void *);
  F(void, set_input_state, void *);
  F(void, init, void);
  F(void, get_system_info, Info *);
  F(bool, load_game, Game *);
  F(void, get_system_av_info, Av *);
  F(void, run, void);
  F(void, unload_game, void);
  F(void, deinit, void);
  set_environment(env);
  set_video_refresh(video);
  set_audio_sample(single);
  set_audio_sample_batch(many);
  set_input_poll(poll);
  set_input_state(state);
  init();
  Info in = {0};
  get_system_info(&in);
  Game g = {v[2], 0, 0, 0};
  if (!in.full) {
    FILE *f = fopen(v[2], "rb");
    if (!f) {
      fprintf(stderr, "no file %s\n", v[2]);
      return 2;
    }
    fseek(f, 0, 2);
    g.size = (size_t)ftell(f);
    rewind(f);
    void *d = malloc(g.size);
    if (fread(d, 1, g.size, f) != g.size)
      return 2;
    g.data = d;
    fclose(f);
  }
  if (!load_game(&g)) {
    fprintf(stderr, "%s doesn't take this file\n", in.name ? in.name : "core");
    return 3;
  }
  Av av = {0};
  get_system_av_info(&av);
  if (use_hw) {
    if (!hw_start(av.g.mw ? (int)av.g.mw : (int)av.g.bw, av.g.mh ? (int)av.g.mh : (int)av.g.bh)) {
      fprintf(stderr, "pngc_emu_host: no GLES context\n");
      return 2;
    }
    if (hw.reset)
      hw.reset();
  }
  time_t start = time(NULL);
  char sum[32] = {0};
  while (!quit && (int)frames < limit && (int)(time(NULL) - start) < timeout) {
    run();
    if (read_checksum(sum, sizeof sum))
      break;
  }
  unload_game();
  deinit();
  if (hw.destroy)
    hw.destroy();
  if (hash_file)
    fclose(hash_file);
  read_checksum(sum, sizeof sum);
  snprintf(path, sizeof path, "%s/emu-summary.json", outdir);
  FILE *js = fopen(path, "w");
  if (js) {
    fprintf(js,
            "{\n  \"core\": \"%s\",\n  \"frames\": %u,\n  \"last_hash\": \"%08x%08x\",\n"
            "  \"checksum\": \"%s\",\n  \"hw_context\": %s\n}\n",
            v[1], frames, (unsigned)(last_hash >> 32), (unsigned)last_hash, sum[0] ? sum : "",
            use_hw ? "true" : "false");
    fclose(js);
  }
  printf("frames %u checksum %s\n", frames, sum[0] ? sum : "(none)");
  return frames > 0 ? 0 : 4;
}
