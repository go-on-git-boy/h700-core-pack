/* menu-picture.so: the menu's first pictures without the graphics chip.
 *
 * The menu program draws its pages itself, with the processor, and uses the graphics driver only to
 * lay a few finished pages over each other and to show them. Opening that driver is the longest wait
 * of the start. This file sits between the menu program and SDL and
 *   1. opens the window and the driver on another processor core,
 *   2. meanwhile keeps the menu's pages in ordinary memory, lays them over each other itself and
 *      shows them through the kernel's screen interface. The menu runs as always, buttons included,
 *   3. once the driver is ready, hands it the pages and steps aside, between two pictures. The screen
 *      keeps the mode it has had since the logo, so there is nothing to see.
 * The empty picture that the menu shows before its first page is left out: the logo stays until then.
 *
 * Steps aside from the start, and the menu starts as it did before, if a TV is connected, the screen is
 * not on yet, or the menu program uses a drawing call that is not known here.
 * Works with any build of the menu; loaded with LD_PRELOAD for the first menu of a start only. */
#define _GNU_SOURCE
#include <SDL.h>
#include <dirent.h>
#include <dlfcn.h>
#include <drm.h>
#include <drm_fourcc.h>
#include <drm_mode.h>
#include <elf.h>
#include <fcntl.h>
#include <link.h>
#include <poll.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>

#include <SDL_syswm.h>

static void mark(const char *what)
{
	struct timespec t;
	char line[120];
	int fd, n;

	clock_gettime(CLOCK_BOOTTIME, &t);
	n = snprintf(line, sizeof line, "%ld.%02ld picture: %s\n", (long)t.tv_sec, t.tv_nsec / 10000000, what);
	fd = open("/run/boot-times", O_WRONLY | O_APPEND | O_CREAT | O_CLOEXEC, 0644);
	if (fd < 0)
		return;
	if (write(fd, line, n) < 0) { /* only a note */ }
	close(fd);
}

#define REAL(name) ({ static typeof(&name) f_; if (!f_) f_ = (typeof(&name))dlsym(RTLD_NEXT, #name); f_; })

/* ---- state ---- */

enum { ASIDE, OURS, DRIVER }; /* not used at all; we show the pictures; the driver does */
static int phase = ASIDE, wanted, buttons, shown_any;

typedef struct Page { /* what the menu knows as an SDL_Texture while we are in use */
	uint32_t *px;     /* always ARGB8888; NULL once the driver has it */
	int w, h, access;
	uint32_t format;
	SDL_BlendMode blend;
	uint8_t a, r, g, b;
	void *staging;    /* while locked, for other formats */
	SDL_Rect lock;
	SDL_Texture *hw;
	struct Page *next, *prev;
} Page;
static Page *pages;

static uint32_t *front;        /* the picture being put together */
static int W, H;
static Page *target;           /* page being drawn on, or NULL for the picture */
static SDL_BlendMode draw_blend = SDL_BLENDMODE_NONE;
static uint8_t dr, dg, db, da = 255;
static SDL_BlendMode premult;

/* the driver, opened by the other thread */
static struct { char title[64]; int x, y, w, h; uint32_t flags; uint32_t rflags; int index; } want;
static SDL_Window *win;
static SDL_Renderer *ren;
static pthread_t opener;
static int opening, opened; /* thread started; thread has finished */
static int our_window, our_renderer, our_context; /* addresses to give to the menu */

/* ---- the screen, through the kernel ---- */

static int card = -1;
static uint32_t crtc_id;
static struct { uint32_t fb, handle, pitch; uint8_t *map; size_t size; } buf[2];
static int back;

static int tv_connected(void)
{
	DIR *d = opendir("/sys/class/drm");
	struct dirent *e;
	int yes = 0;

	while (d && (e = readdir(d))) {
		char path[300], s[16] = "";
		int fd;

		if (!strstr(e->d_name, "HDMI"))
			continue;
		snprintf(path, sizeof path, "/sys/class/drm/%s/status", e->d_name);
		fd = open(path, O_RDONLY | O_CLOEXEC);
		if (fd >= 0) {
			if (read(fd, s, sizeof s - 1) > 0 && !strncmp(s, "connected", 9))
				yes = 1;
			close(fd);
		}
	}
	if (d)
		closedir(d);
	return yes;
}

static void screen_close(void)
{
	if (card < 0)
		return;
	for (int i = 0; i < 2; i++) {
		if (buf[i].map)
			munmap(buf[i].map, buf[i].size);
		buf[i].map = NULL;
	}
	close(card); /* takes the buffers with it */
	card = -1;
}

/* Takes the screen as it is: same mode, same size, only our picture in place of the logo's. */
static int screen_open(int w, int h)
{
	uint32_t crtcs[8], conns[8], encs[8];
	struct drm_mode_card_res res = { .crtc_id_ptr = (uintptr_t)crtcs, .count_crtcs = 8,
		.connector_id_ptr = (uintptr_t)conns, .count_connectors = 8,
		.encoder_id_ptr = (uintptr_t)encs, .count_encoders = 8 };
	struct drm_mode_crtc now = { 0 };

	card = open("/dev/dri/card0", O_RDWR | O_CLOEXEC);
	if (card < 0)
		return 0;
	ioctl(card, DRM_IOCTL_SET_MASTER, 0);
	if (ioctl(card, DRM_IOCTL_MODE_GETRESOURCES, &res))
		goto no;
	for (uint32_t i = 0; i < res.count_crtcs && i < 8; i++) {
		struct drm_mode_crtc c = { .crtc_id = crtcs[i] };

		if (!ioctl(card, DRM_IOCTL_MODE_GETCRTC, &c) && c.mode_valid && c.fb_id) {
			if (now.crtc_id)
				goto no; /* two screens on: not ours to sort out */
			now = c;
		}
	}
	if (!now.crtc_id || now.mode.hdisplay != w || now.mode.vdisplay != h)
		goto no;
	crtc_id = now.crtc_id;
	for (int i = 0; i < 2; i++) {
		struct drm_mode_create_dumb d = { .width = w, .height = h, .bpp = 32 };
		struct drm_mode_map_dumb m = { 0 };
		struct drm_mode_fb_cmd fb = { .width = w, .height = h, .bpp = 32, .depth = 24 };

		if (ioctl(card, DRM_IOCTL_MODE_CREATE_DUMB, &d))
			goto no;
		fb.handle = m.handle = d.handle;
		fb.pitch = d.pitch;
		if (ioctl(card, DRM_IOCTL_MODE_MAP_DUMB, &m) || ioctl(card, DRM_IOCTL_MODE_ADDFB, &fb))
			goto no;
		buf[i].fb = fb.fb_id;
		buf[i].pitch = d.pitch;
		buf[i].size = d.size;
		buf[i].map = mmap(0, d.size, PROT_READ | PROT_WRITE, MAP_SHARED, card, m.offset);
		if (buf[i].map == MAP_FAILED) {
			buf[i].map = NULL;
			goto no;
		}
	}
	return 1;
no:
	screen_close();
	return 0;
}

/* Shows the picture and waits until it is on the screen, as SDL does. */
static int screen_show(void)
{
	struct drm_mode_crtc_page_flip flip = { .crtc_id = crtc_id, .fb_id = buf[back].fb, .flags = DRM_MODE_PAGE_FLIP_EVENT };
	struct pollfd p = { .fd = card, .events = POLLIN };
	char event[256];

	for (int y = 0; y < H; y++)
		memcpy(buf[back].map + (size_t)y * buf[back].pitch, front + (size_t)y * W, (size_t)W * 4);
	if (ioctl(card, DRM_IOCTL_MODE_PAGE_FLIP, &flip))
		return 0;
	if (poll(&p, 1, 100) == 1 && read(card, event, sizeof event) < 0) { /* only its arrival counts */ }
	back ^= 1;
	return 1;
}

/* ---- laying pages over each other ---- */

static inline uint32_t mul255(uint32_t a, uint32_t b)
{
	uint32_t t = a * b + 128;

	return (t + (t >> 8)) >> 8;
}

/* one line of pixels: s over d, the way the graphics chip blends */
static void line(uint32_t *restrict d, const uint32_t *restrict s, int n, const Page *p)
{
	const uint32_t pa = p->a, pr = p->r, pg = p->g, pb = p->b;
	const int plain = pa == 255 && (pr & pg & pb) == 255, pre = p->blend == premult, none = p->blend == SDL_BLENDMODE_NONE;

	if (plain && none) {
		memcpy(d, s, (size_t)n * 4);
		return;
	}
	for (int i = 0; i < n; i++) {
		uint32_t c = s[i], a = c >> 24, r = c >> 16 & 255, g = c >> 8 & 255, b = c & 255, t, q, k;

		if (!plain) {
			a = mul255(a, pa);
			r = mul255(r, pr);
			g = mul255(g, pg);
			b = mul255(b, pb);
		}
		if (none) {
			d[i] = a << 24 | r << 16 | g << 8 | b;
			continue;
		}
		if (!pre) {
			if (!a)
				continue;
			r = mul255(r, a);
			g = mul255(g, a);
			b = mul255(b, a);
		} else if (!(a | r | g | b)) {
			continue;
		}
		t = d[i];
		k = 255 - a;
		a += mul255(t >> 24, k);
		q = r + mul255(t >> 16 & 255, k);
		r = q > 255 ? 255 : q;
		q = g + mul255(t >> 8 & 255, k);
		g = q > 255 ? 255 : q;
		q = b + mul255(t & 255, k);
		b = q > 255 ? 255 : q;
		d[i] = (a > 255 ? 255 : a) << 24 | r << 16 | g << 8 | b;
	}
}

static inline uint32_t mix(uint32_t a, uint32_t b, uint32_t f) /* f: 0 to 256 */
{
	uint32_t rb = ((a & 0xff00ff) * (256 - f) + (b & 0xff00ff) * f) >> 8 & 0xff00ff;
	uint32_t ag = (a >> 8 & 0xff00ff) * (256 - f) + (b >> 8 & 0xff00ff) * f;

	return rb | (ag & 0xff00ff00);
}

static void lay(uint32_t *dst, int dw, int dh, const Page *p, const SDL_Rect *sr, const SDL_Rect *dr_)
{
	SDL_Rect s = sr ? *sr : (SDL_Rect){ 0, 0, p->w, p->h }, d = dr_ ? *dr_ : (SDL_Rect){ 0, 0, dw, dh };
	int x0 = d.x < 0 ? 0 : d.x, x1 = d.x + d.w > dw ? dw : d.x + d.w, y0 = d.y < 0 ? 0 : d.y, y1 = d.y + d.h > dh ? dh : d.y + d.h;
	uint32_t *tmp = NULL;

	if (s.x < 0 || s.y < 0 || s.x + s.w > p->w || s.y + s.h > p->h) { /* SDL cuts it to the page as well */
		SDL_Rect whole = { 0, 0, p->w, p->h }, cut;

		if (!REAL(SDL_IntersectRect)(&s, &whole, &cut))
			return;
		s = cut;
	}
	if (x0 >= x1 || y0 >= y1 || s.w <= 0 || s.h <= 0 || !p->a)
		return;
	if (s.w == d.w && s.h == d.h) {
		for (int y = y0; y < y1; y++)
			line(dst + (size_t)y * dw + x0, p->px + (size_t)(s.y + y - d.y) * p->w + s.x + x0 - d.x, x1 - x0, p);
		return;
	}
	tmp = malloc((size_t)(x1 - x0) * 4);
	for (int y = y0; tmp && y < y1; y++) { /* between the nearest four pixels, like the chip */
		long long fy = ((2ll * (y - d.y) + 1) * s.h * 128) / d.h - 128;
		int sy = fy < 0 ? 0 : fy >> 8, sy2 = sy + 1 < s.h ? sy + 1 : s.h - 1, ky = fy < 0 ? 0 : fy & 255;
		const uint32_t *a = p->px + (size_t)(s.y + sy) * p->w + s.x, *b = p->px + (size_t)(s.y + sy2) * p->w + s.x;

		for (int x = x0; x < x1; x++) {
			long long fx = ((2ll * (x - d.x) + 1) * s.w * 128) / d.w - 128;
			int sx = fx < 0 ? 0 : fx >> 8, sx2 = sx + 1 < s.w ? sx + 1 : s.w - 1, kx = fx < 0 ? 0 : fx & 255;

			tmp[x - x0] = mix(mix(a[sx], a[sx2], kx), mix(b[sx], b[sx2], kx), ky);
		}
		line(dst + (size_t)y * dw + x0, tmp, x1 - x0, p);
	}
	free(tmp);
}

/* ---- opening the driver beside the menu ---- */

static void *open_driver(void *unused)
{
	win = REAL(SDL_CreateWindow)(want.title, want.x, want.y, want.w, want.h, want.flags);
	mark(win ? "driver: window ready" : "driver: no window");
	if (win)
		ren = REAL(SDL_CreateRenderer)(win, want.index, want.rflags);
	if (ren) {
		/* one small drawing of each kind, unseen: the driver builds or loads its programs for it now */
		SDL_Texture *t = REAL(SDL_CreateTexture)(ren, SDL_PIXELFORMAT_ARGB8888, SDL_TEXTUREACCESS_TARGET, 16, 16);
		SDL_Texture *s = REAL(SDL_CreateTexture)(ren, SDL_PIXELFORMAT_ARGB8888, SDL_TEXTUREACCESS_STREAMING, 16, 16);

		if (t && s) {
			REAL(SDL_SetRenderTarget)(ren, t);
			REAL(SDL_RenderClear)(ren);
			REAL(SDL_SetTextureBlendMode)(s, premult);
			REAL(SDL_RenderCopy)(ren, s, NULL, NULL);
			REAL(SDL_SetTextureBlendMode)(s, SDL_BLENDMODE_BLEND);
			REAL(SDL_RenderCopy)(ren, s, NULL, NULL);
			REAL(SDL_SetRenderTarget)(ren, NULL);
			REAL(SDL_RenderFlush)(ren);
		}
		if (t)
			REAL(SDL_DestroyTexture)(t);
		if (s)
			REAL(SDL_DestroyTexture)(s);
		REAL(SDL_GL_MakeCurrent)(win, NULL); /* the menu's own thread goes on with it */
	}
	mark(ren ? "driver: ready behind the menu" : "driver: not available, the menu stays without it");
	__atomic_store_n(&opened, 1, __ATOMIC_RELEASE);
	return unused;
}

static SDL_Texture *to_driver(Page *p)
{
	SDL_Texture *t = REAL(SDL_CreateTexture)(ren, p->format, p->access, p->w, p->h);

	if (!t)
		return NULL;
	if (p->format == SDL_PIXELFORMAT_ARGB8888) {
		REAL(SDL_UpdateTexture)(t, NULL, p->px, p->w * 4);
	} else {
		int pitch = p->w * SDL_BYTESPERPIXEL(p->format);
		void *m = malloc((size_t)pitch * p->h);

		if (m && !REAL(SDL_ConvertPixels)(p->w, p->h, SDL_PIXELFORMAT_ARGB8888, p->px, p->w * 4, p->format, m, pitch))
			REAL(SDL_UpdateTexture)(t, NULL, m, pitch);
		free(m);
	}
	REAL(SDL_SetTextureBlendMode)(t, p->blend);
	REAL(SDL_SetTextureAlphaMod)(t, p->a);
	REAL(SDL_SetTextureColorMod)(t, p->r, p->g, p->b);
	return t;
}

/* Between two pictures: gives the pages to the driver. Our last picture stays on the screen until the
 * driver's first one replaces it. */
static void hand_over(void)
{
	SDL_SysWMinfo info;
	int ok = 1;

	if (phase != OURS || !opening || target)
		return;
	pthread_join(opener, NULL);
	opening = 0;
	if (!ren)
		return;
	for (Page *p = pages; p && ok; p = p->next)
		ok = (p->hw = to_driver(p)) != NULL;
	SDL_VERSION(&info.version);
	if (!ok || !REAL(SDL_GetWindowWMInfo)(win, &info) || info.subsystem != SDL_SYSWM_KMSDRM) {
		for (Page *p = pages; p; p = p->next) {
			if (p->hw)
				REAL(SDL_DestroyTexture)(p->hw);
			p->hw = NULL;
		}
		mark("handing over failed, the menu stays without the driver");
		return;
	}
	ioctl(card, DRM_IOCTL_DROP_MASTER, 0);
	if (ioctl(info.info.kmsdrm.drm_fd, DRM_IOCTL_SET_MASTER, 0)) {
		ioctl(card, DRM_IOCTL_SET_MASTER, 0);
		mark("the driver can't have the screen, the menu stays without it");
		return;
	}
	for (Page *p = pages; p; p = p->next) {
		free(p->px);
		p->px = NULL;
	}
	REAL(SDL_SetRenderDrawBlendMode)(ren, draw_blend);
	REAL(SDL_SetRenderDrawColor)(ren, dr, dg, db, da);
	phase = DRIVER;
	mark("handed over to the driver");
}

/* ---- may we? ---- */

static const char *const known[] = {
	"SDL_CreateRenderer", "SDL_CreateTexture", "SDL_CreateTextureFromSurface", "SDL_CreateWindow", "SDL_DestroyRenderer",
	"SDL_DestroyTexture", "SDL_DestroyWindow", "SDL_GL_CreateContext", "SDL_GL_DeleteContext", "SDL_GL_MakeCurrent",
	"SDL_GL_SetAttribute", "SDL_GetRendererInfo", "SDL_GetRendererOutputSize", "SDL_LockTexture", "SDL_RenderClear",
	"SDL_RenderCopy", "SDL_RenderFlush", "SDL_RenderPresent", "SDL_RenderReadPixels", "SDL_SetRenderDrawBlendMode",
	"SDL_SetRenderDrawColor", "SDL_SetRenderTarget", "SDL_SetTextureAlphaMod", "SDL_SetTextureBlendMode",
	"SDL_SetTextureColorMod", "SDL_UnlockTexture", "SDL_UpdateTexture", "glFinish", "glViewport",
};

/* Goes through what the menu program itself takes from its libraries. */
static int program(struct dl_phdr_info *i, size_t size, void *result)
{
	const ElfW(Dyn) *d = NULL;
	const ElfW(Sym) *sym = NULL;
	const char *str = NULL;
	const uint32_t *gnu = NULL, *hash = NULL;
	uint32_t n = 0;

	(void)size;
	for (int k = 0; k < i->dlpi_phnum; k++)
		if (i->dlpi_phdr[k].p_type == PT_DYNAMIC)
			d = (const void *)(i->dlpi_addr + i->dlpi_phdr[k].p_vaddr);
	for (; d && d->d_tag; d++) {
		if (d->d_tag == DT_SYMTAB) sym = (const void *)d->d_un.d_ptr;
		if (d->d_tag == DT_STRTAB) str = (const void *)d->d_un.d_ptr;
		if (d->d_tag == DT_GNU_HASH) gnu = (const void *)d->d_un.d_ptr;
		if (d->d_tag == DT_HASH) hash = (const void *)d->d_un.d_ptr;
	}
	if (!sym || !str || (!gnu && !hash))
		return 1; /* the first one is the program: that is all we look at */
	n = hash ? hash[1] : gnu[1]; /* with the newer table, the names taken from libraries come first */
	*(int *)result = 1;
	for (uint32_t k = 1; k < n; k++) {
		const char *name = str + sym[k].st_name;
		int about = sym[k].st_shndx == SHN_UNDEF && ((!strncmp(name, "gl", 2) && name[2] >= 'A' && name[2] <= 'Z') || !strncmp(name, "egl", 3) ||
			!strncmp(name, "SDL_GL_", 7) || !strncmp(name, "SDL_Render", 10) || !strncmp(name, "SDL_Vulkan", 10) ||
			(!strncmp(name, "SDL_", 4) && (strstr(name, "Texture") || strstr(name, "Window") || strstr(name, "Renderer") || strstr(name, "RenderT") || strstr(name, "RenderD"))));

		for (unsigned j = 0; about && j < sizeof known / sizeof *known; j++)
			if (!strcmp(name, known[j]))
				about = 0;
		if (about) {
			char s[100];

			snprintf(s, sizeof s, "not used, unknown call %s", name);
			mark(s);
			*(int *)result = 0;
		}
	}
	return 1;
}

__attribute__((constructor)) static void loaded(void)
{
	int ok = 0;

	dl_iterate_phdr(program, &ok);
	wanted = ok && sizeof(void *) == 8;
}

/* ---- what the menu program calls ---- */

int SDL_InitSubSystem(Uint32 flags)
{
	if (flags & SDL_INIT_JOYSTICK)
		buttons = 1;
	return REAL(SDL_InitSubSystem)(flags);
}

SDL_Window *SDL_CreateWindow(const char *title, int x, int y, int w, int h, Uint32 flags)
{
	if (!wanted || phase != ASIDE)
		return REAL(SDL_CreateWindow)(title, x, y, w, h, flags);
	wanted = 0; /* once only */
	if (tv_connected()) {
		mark("not used, a TV is connected");
	} else if (!screen_open(w, h)) {
		mark("not used, the screen is not on in the menu's size");
	} else if (!(front = calloc((size_t)w * h, 4))) {
		screen_close();
	} else {
		W = w;
		H = h;
		snprintf(want.title, sizeof want.title, "%s", title ? title : "");
		want.x = x;
		want.y = y;
		want.w = w;
		want.h = h;
		want.flags = flags;
		premult = REAL(SDL_ComposeCustomBlendMode)(SDL_BLENDFACTOR_ONE, SDL_BLENDFACTOR_ONE_MINUS_SRC_ALPHA, SDL_BLENDOPERATION_ADD,
			SDL_BLENDFACTOR_ONE, SDL_BLENDFACTOR_ONE_MINUS_SRC_ALPHA, SDL_BLENDOPERATION_ADD);
		phase = OURS;
		return (SDL_Window *)&our_window;
	}
	return REAL(SDL_CreateWindow)(title, x, y, w, h, flags);
}

SDL_Renderer *SDL_CreateRenderer(SDL_Window *w, int index, Uint32 flags)
{
	if (phase == ASIDE)
		return REAL(SDL_CreateRenderer)(w, index, flags);
	want.index = index;
	want.rflags = flags;
	if (!pthread_create(&opener, NULL, open_driver, NULL)) {
		opening = 1;
	} else {
		open_driver(NULL); /* then one after the other */
	}
	return (SDL_Renderer *)&our_renderer;
}

/* The menu opens a second drawing context that it never draws with. */
SDL_GLContext SDL_GL_CreateContext(SDL_Window *w)
{
	return phase == ASIDE ? REAL(SDL_GL_CreateContext)(w) : (SDL_GLContext)&our_context;
}
int SDL_GL_MakeCurrent(SDL_Window *w, SDL_GLContext c)
{
	return phase == ASIDE ? REAL(SDL_GL_MakeCurrent)(w, c) : 0;
}
void SDL_GL_DeleteContext(SDL_GLContext c)
{
	if (phase == ASIDE)
		REAL(SDL_GL_DeleteContext)(c);
}
int SDL_GL_SetAttribute(SDL_GLattr a, int v)
{
	return phase == ASIDE ? REAL(SDL_GL_SetAttribute)(a, v) : 0;
}
void glViewport(int x, int y, int w, int h)
{
	static void (*f)(int, int, int, int);

	if (phase != ASIDE)
		return;
	if (!f)
		f = dlsym(RTLD_NEXT, "glViewport");
	f(x, y, w, h);
}
void glFinish(void)
{
	static void (*f)(void);

	if (phase == OURS)
		return;
	if (!f)
		f = dlsym(RTLD_NEXT, "glFinish");
	f();
}

int SDL_GetRendererInfo(SDL_Renderer *r, SDL_RendererInfo *i)
{
	if (phase == ASIDE)
		return REAL(SDL_GetRendererInfo)(r, i);
	if (phase == DRIVER)
		return REAL(SDL_GetRendererInfo)(ren, i);
	*i = (SDL_RendererInfo){ .name = "menu-picture", .flags = want.rflags, .num_texture_formats = 1,
		.texture_formats = { SDL_PIXELFORMAT_ARGB8888 }, .max_texture_width = 4096, .max_texture_height = 4096 };
	return 0;
}
int SDL_GetRendererOutputSize(SDL_Renderer *r, int *w, int *h)
{
	if (phase == ASIDE)
		return REAL(SDL_GetRendererOutputSize)(r, w, h);
	if (phase == DRIVER)
		return REAL(SDL_GetRendererOutputSize)(ren, w, h);
	if (w)
		*w = target ? target->w : W;
	if (h)
		*h = target ? target->h : H;
	return 0;
}

SDL_Texture *SDL_CreateTexture(SDL_Renderer *r, Uint32 format, int access, int w, int h)
{
	Page *p;

	if (phase == ASIDE)
		return REAL(SDL_CreateTexture)(r, format, access, w, h);
	p = calloc(1, sizeof *p);
	if (!p)
		return NULL;
	*p = (Page){ .w = w, .h = h, .access = access, .format = format, .blend = SDL_BLENDMODE_NONE, .a = 255, .r = 255, .g = 255, .b = 255 };
	if (phase == DRIVER)
		p->hw = REAL(SDL_CreateTexture)(ren, format, access, w, h);
	else if (w > 0 && h > 0 && SDL_BYTESPERPIXEL(format))
		p->px = calloc((size_t)w * h, 4);
	if (!p->hw && !p->px) {
		free(p);
		return NULL;
	}
	p->next = pages;
	if (pages)
		pages->prev = p;
	pages = p;
	return (SDL_Texture *)p;
}

int SDL_UpdateTexture(SDL_Texture *t, const SDL_Rect *r, const void *pixels, int pitch)
{
	Page *p = (Page *)t;
	SDL_Rect a, whole;

	if (phase == ASIDE)
		return REAL(SDL_UpdateTexture)(t, r, pixels, pitch);
	if (p->hw)
		return REAL(SDL_UpdateTexture)(p->hw, r, pixels, pitch);
	whole = (SDL_Rect){ 0, 0, p->w, p->h };
	a = r ? *r : whole;
	if (a.x < 0 || a.y < 0 || a.x + a.w > p->w || a.y + a.h > p->h || a.w <= 0 || a.h <= 0)
		return -1;
	return REAL(SDL_ConvertPixels)(a.w, a.h, p->format, pixels, pitch, SDL_PIXELFORMAT_ARGB8888, p->px + (size_t)a.y * p->w + a.x, p->w * 4);
}

SDL_Texture *SDL_CreateTextureFromSurface(SDL_Renderer *r, SDL_Surface *s)
{
	SDL_Surface *c;
	SDL_Texture *t;

	if (phase == ASIDE)
		return REAL(SDL_CreateTextureFromSurface)(r, s);
	if (phase == DRIVER) {
		Page *p = calloc(1, sizeof *p);

		if (p && (p->hw = REAL(SDL_CreateTextureFromSurface)(ren, s))) {
			p->w = s->w;
			p->h = s->h;
			p->next = pages;
			if (pages)
				pages->prev = p;
			pages = p;
			return (SDL_Texture *)p;
		}
		free(p);
		return NULL;
	}
	c = s ? REAL(SDL_ConvertSurfaceFormat)(s, SDL_PIXELFORMAT_ARGB8888, 0) : NULL;
	if (!c)
		return NULL;
	t = SDL_CreateTexture(r, SDL_PIXELFORMAT_ARGB8888, SDL_TEXTUREACCESS_STATIC, c->w, c->h);
	if (t) { /* SDL takes these over from the surface too */
		Page *p = (Page *)t;

		SDL_UpdateTexture(t, NULL, c->pixels, c->pitch);
		SDL_GetSurfaceBlendMode(s, &p->blend);
		SDL_GetSurfaceAlphaMod(s, &p->a);
		SDL_GetSurfaceColorMod(s, &p->r, &p->g, &p->b);
	}
	SDL_FreeSurface(c);
	return t;
}

void SDL_DestroyTexture(SDL_Texture *t)
{
	Page *p = (Page *)t;

	if (phase == ASIDE || !p) {
		REAL(SDL_DestroyTexture)(t);
		return;
	}
	if (target == p)
		target = NULL;
	if (p->next)
		p->next->prev = p->prev;
	if (p->prev)
		p->prev->next = p->next;
	else
		pages = p->next;
	if (p->hw)
		REAL(SDL_DestroyTexture)(p->hw);
	free(p->px);
	free(p->staging);
	free(p);
}

int SDL_LockTexture(SDL_Texture *t, const SDL_Rect *r, void **pixels, int *pitch)
{
	Page *p = (Page *)t;

	if (phase == ASIDE)
		return REAL(SDL_LockTexture)(t, r, pixels, pitch);
	if (p->hw)
		return REAL(SDL_LockTexture)(p->hw, r, pixels, pitch);
	p->lock = r ? *r : (SDL_Rect){ 0, 0, p->w, p->h };
	if (p->format == SDL_PIXELFORMAT_ARGB8888) {
		*pixels = p->px + (size_t)p->lock.y * p->w + p->lock.x;
		*pitch = p->w * 4;
		return 0;
	}
	*pitch = p->lock.w * SDL_BYTESPERPIXEL(p->format);
	free(p->staging);
	*pixels = p->staging = calloc(p->lock.h, *pitch);
	return p->staging ? 0 : -1;
}
void SDL_UnlockTexture(SDL_Texture *t)
{
	Page *p = (Page *)t;

	if (phase == ASIDE) {
		REAL(SDL_UnlockTexture)(t);
	} else if (p->hw) {
		REAL(SDL_UnlockTexture)(p->hw);
	} else if (p->staging) {
		SDL_UpdateTexture(t, &p->lock, p->staging, p->lock.w * SDL_BYTESPERPIXEL(p->format));
		free(p->staging);
		p->staging = NULL;
	}
}

int SDL_SetTextureBlendMode(SDL_Texture *t, SDL_BlendMode m)
{
	Page *p = (Page *)t;

	if (phase == ASIDE)
		return REAL(SDL_SetTextureBlendMode)(t, m);
	p->blend = m;
	return p->hw ? REAL(SDL_SetTextureBlendMode)(p->hw, m) : 0;
}
int SDL_SetTextureAlphaMod(SDL_Texture *t, Uint8 a)
{
	Page *p = (Page *)t;

	if (phase == ASIDE)
		return REAL(SDL_SetTextureAlphaMod)(t, a);
	p->a = a;
	return p->hw ? REAL(SDL_SetTextureAlphaMod)(p->hw, a) : 0;
}
int SDL_SetTextureColorMod(SDL_Texture *t, Uint8 r, Uint8 g, Uint8 b)
{
	Page *p = (Page *)t;

	if (phase == ASIDE)
		return REAL(SDL_SetTextureColorMod)(t, r, g, b);
	p->r = r;
	p->g = g;
	p->b = b;
	return p->hw ? REAL(SDL_SetTextureColorMod)(p->hw, r, g, b) : 0;
}

int SDL_SetRenderDrawBlendMode(SDL_Renderer *r, SDL_BlendMode m)
{
	draw_blend = m;
	return phase == OURS ? 0 : REAL(SDL_SetRenderDrawBlendMode)(phase == ASIDE ? r : ren, m);
}
int SDL_SetRenderDrawColor(SDL_Renderer *r, Uint8 cr, Uint8 cg, Uint8 cb, Uint8 ca)
{
	dr = cr;
	dg = cg;
	db = cb;
	da = ca;
	return phase == OURS ? 0 : REAL(SDL_SetRenderDrawColor)(phase == ASIDE ? r : ren, cr, cg, cb, ca);
}
int SDL_SetRenderTarget(SDL_Renderer *r, SDL_Texture *t)
{
	if (phase == ASIDE)
		return REAL(SDL_SetRenderTarget)(r, t);
	target = (Page *)t;
	return phase == OURS ? 0 : REAL(SDL_SetRenderTarget)(ren, target ? target->hw : NULL);
}
int SDL_RenderClear(SDL_Renderer *r)
{
	uint32_t c = (uint32_t)da << 24 | (uint32_t)dr << 16 | (uint32_t)dg << 8 | db, *d;
	size_t n;

	if (phase != OURS)
		return REAL(SDL_RenderClear)(phase == ASIDE ? r : ren);
	d = target ? target->px : front;
	n = target ? (size_t)target->w * target->h : (size_t)W * H;
	while (n--)
		*d++ = c;
	return 0;
}
int SDL_RenderCopy(SDL_Renderer *r, SDL_Texture *t, const SDL_Rect *s, const SDL_Rect *d)
{
	Page *p = (Page *)t;

	if (phase == ASIDE)
		return REAL(SDL_RenderCopy)(r, t, s, d);
	if (!p)
		return -1;
	if (phase == DRIVER)
		return REAL(SDL_RenderCopy)(ren, p->hw, s, d);
	lay(target ? target->px : front, target ? target->w : W, target ? target->h : H, p, s, d);
	return 0;
}
int SDL_RenderFlush(SDL_Renderer *r)
{
	return phase == OURS ? 0 : REAL(SDL_RenderFlush)(phase == ASIDE ? r : ren);
}
int SDL_RenderReadPixels(SDL_Renderer *r, const SDL_Rect *a, Uint32 format, void *pixels, int pitch)
{
	int w = target ? target->w : W, h = target ? target->h : H;
	SDL_Rect all = { 0, 0, w, h }, q = all;

	if (phase != OURS)
		return REAL(SDL_RenderReadPixels)(phase == ASIDE ? r : ren, a, format, pixels, pitch);
	if (a && !REAL(SDL_IntersectRect)(a, &all, &q))
		return 0;
	if (!format)
		format = SDL_PIXELFORMAT_ARGB8888;
	if (a) /* what lies outside is left as it is, as in SDL */
		pixels = (char *)pixels + (q.y - a->y) * pitch + (q.x - a->x) * SDL_BYTESPERPIXEL(format);
	return REAL(SDL_ConvertPixels)(q.w, q.h, SDL_PIXELFORMAT_ARGB8888, (target ? target->px : front) + (size_t)q.y * w + q.x, w * 4, format, pixels, pitch);
}

void SDL_RenderPresent(SDL_Renderer *r)
{
	static int count, after;

	if (phase != OURS) {
		REAL(SDL_RenderPresent)(phase == ASIDE ? r : ren);
		if (phase == DRIVER && card >= 0 && ++after == 3)
			screen_close(); /* the driver's own pictures have replaced ours by now */
		return;
	}
	if (!buttons && ++count < 30)
		return; /* the empty screen before the first page: leave the logo */
	if (!screen_show()) {
		mark("the kernel didn't take a picture, waiting for the driver");
		hand_over();
		return;
	}
	if (!shown_any++)
		mark("first picture of the menu, without the driver");
	if (opening && __atomic_load_n(&opened, __ATOMIC_ACQUIRE))
		hand_over();
}

/* The menu ends, for a game or a tool: only with the driver, so that all is left as usual. */
void SDL_DestroyRenderer(SDL_Renderer *r)
{
	if (phase == ASIDE) {
		REAL(SDL_DestroyRenderer)(r);
		return;
	}
	target = NULL;
	hand_over();
	if (ren)
		REAL(SDL_DestroyRenderer)(ren);
	ren = NULL;
}
void SDL_DestroyWindow(SDL_Window *w)
{
	if (phase == ASIDE) {
		REAL(SDL_DestroyWindow)(w);
		return;
	}
	if (win)
		REAL(SDL_DestroyWindow)(win);
	win = NULL;
	screen_close();
}
