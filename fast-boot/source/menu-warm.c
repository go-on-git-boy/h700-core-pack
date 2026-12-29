/* menu-warm: does the slow, repeatable part of the menu's start ahead of it, on another
 * processor core, while the start scripts are still running, and then ends.
 *
 *   menu-warm start           reads the system's part of the start scripts and small programs, first
 *                             of all, so that the scripts never wait behind the bigger reads below.
 *   menu-warm screen          opens the graphics driver once the way SDL will, without touching
 *                             the picture. The driver's files are then in memory, and the
 *                             graphics chip has been set up, when the menu asks for them.
 *   menu-warm card SD [SECS]  waits up to SECS (one digit, 9) for the card at SD, then reads what the
 *                             scripts and the menu will want from it, and from the second card
 *                             once that is there.
 *   menu-warm second LIST          the folders of the second card, in a few big reads. Opening a folder makes the
 *                             kernel read all of it, in pieces of 512 bytes, and the menu opens every
 *                             folder there. LIST says where they are; it was made in the last start.
 *                             Not before the card is mounted: mounting throws away what was read.
 *   menu-warm again DEV AT    makes the memory hold the folders at AT of the mounted card DEV and nothing else of
 *                             that card, before LIST is written anew. Without it LIST would carry on for ever
 *                             everything that it once had.
 *   menu-warm note LIST       writes down which card LIST is about. LIST isn't used for another card.
 *
 * It only reads. If it fails, is stopped or is missing, the menu starts as it did before. */
#define _GNU_SOURCE
#include <dirent.h>
#undef __GLIBC_USE_C2X_STRTOL /* the handheld's C library is older than its names for sscanf */
#define __GLIBC_USE_C2X_STRTOL 0
#undef __GLIBC_USE_C23_STRTOL
#define __GLIBC_USE_C23_STRTOL 0
#include <dlfcn.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#define BUDGET (40l << 20) /* most that is ever read ahead */
#define DONE "/run/second-card.ahead" /* the part "second" does it, frontend-wrap says */

static void mark(const char *what)
{
	struct timespec t;
	char line[96];
	int fd, n;

	clock_gettime(CLOCK_BOOTTIME, &t);
	n = snprintf(line, sizeof line, "%ld.%02ld ahead: %s\n", (long)t.tv_sec, t.tv_nsec / 10000000, what);
	fd = open("/run/boot-times", O_WRONLY | O_APPEND | O_CREAT | O_CLOEXEC, 0644);
	if (fd < 0)
		return;
	if (write(fd, line, n) < 0) { /* only a note */ }
	close(fd);
}

/* ---- reading ---- */

static long budget = BUDGET;

/* Reads a file into memory, one piece at a time: the start scripts read from the same card, and
 * would wait behind a long queue. */
static void take(int at, const char *name)
{
	static __thread char piece[128 << 10];
	int fd = openat(at, name, O_RDONLY | O_CLOEXEC);
	struct stat s;

	if (fd < 0)
		return;
	if (!fstat(fd, &s) && S_ISREG(s.st_mode) && s.st_size <= 16 << 20 && budget >= s.st_size) {
		budget -= s.st_size;
		while (read(fd, piece, sizeof piece) > 0)
			;
	}
	close(fd);
}

static int start(void)
{
	static const char *const files[] = {
		"/usr/sbin/frontend-session", "/usr/sbin/nextui-overlay", "/usr/share/nextui/skip.sh",
		"/usr/share/nextui/common/launch.sh", "/usr/share/nextui/common/governor.sh",
		"/usr/share/nextui/common/second-card.sh", "/usr/share/nextui/h700/paks/MinUI.pak/launch.sh",
		"/usr/share/nextui/h700/bin/h700-init.sh", "/usr/share/nextui/h700/bin/h700-device.sh",
		"/usr/share/nextui/h700/bin/governor.sh", "/usr/share/nextui/h700/bin/run_hooks.sh",
		"/data/boot-speed/launch.fast.sh", "/data/boot-speed/common.fast.sh", "/data/boot-speed/hook.first.zb",
		"/data/baseos2/frontend-wrap", "/data/boot-speed/menu-start.so",
		"/usr/share/nextui/h700/bin/keymon.elf", "/usr/share/nextui/h700/lib/libmsettings.so",
		"/usr/share/nextui/h700/bin/nextui.elf", "/usr/share/nextui/h700/lib/libSDL2-2.0.so.0",
	};

	for (unsigned i = 0; i < sizeof files / sizeof *files; i++)
		take(AT_FDCWD, files[i]);
	mark("start files in memory");
	return 0;
}

/* ---- screen ---- */

#define EGL_CONTEXT_CLIENT_VERSION 0x3098
#define EGL_SURFACE_TYPE 0x3033
#define EGL_WINDOW_BIT 0x0004
#define EGL_RENDERABLE_TYPE 0x3040
#define EGL_OPENGL_ES2_BIT 0x0004
#define EGL_NONE 0x3038
#define EGL_OPENGL_ES_API 0x30A0
#define EGL_PLATFORM_GBM 0x31D7
#define GL_FRAGMENT_SHADER 0x8B30
#define GL_VERTEX_SHADER 0x8B31
#define DROP_MASTER _IO('d', 0x1f)

static void *lib(const char *name)
{
	return dlopen(name, RTLD_NOW | RTLD_GLOBAL);
}

/* the libraries of the menu program itself: found through LD_LIBRARY_PATH */
static void *menu_libs(void *unused)
{
	static const char *const names[] = { "libSDL2-2.0.so.0", "libSDL2_image-2.0.so.0", "libSDL2_ttf-2.0.so.0", "libmsettings.so" };

	(void)unused;
	for (unsigned i = 0; i < sizeof names / sizeof *names; i++)
		lib(names[i]);
	return NULL;
}

/* The menu program has been started: whatever is left would only be in its way. */
static int too_late(void)
{
	return !access("/run/menu-starting", F_OK);
}

static int screen(void)
{
	pthread_t t;
	int threaded = !pthread_create(&t, NULL, menu_libs, NULL), ok = 1;
	/* The driver of the screen, as SDL opens it. Whoever opens it first becomes its owner:
	 * give that up at once, or the menu could not show anything. */
	int fd = -1;

	for (int n = 0; n < 200 && fd < 0; n++) {
		fd = open("/dev/dri/card0", O_RDWR | O_CLOEXEC);
		if (fd < 0)
			usleep(10000);
	}
	if (fd < 0)
		return 1;
	ioctl(fd, DROP_MASTER, 0);

	if (too_late())
		return 0;
	void *gbm = lib("libgbm.so.1"), *egl = lib("libEGL.so.1"), *gl = lib("libGLESv2.so.2");
	if (!gbm || !egl || !gl)
		return 1;
#define F(l, r, n, ...) r (*n)(__VA_ARGS__) = (r (*)(__VA_ARGS__))dlsym(l, #n); if (!n) return 1
	F(gbm, void *, gbm_create_device, int);
	F(egl, void *, eglGetPlatformDisplay, unsigned, void *, const intptr_t *);
	F(egl, unsigned, eglInitialize, void *, int *, int *);
	F(egl, unsigned, eglBindAPI, unsigned);
	F(egl, unsigned, eglChooseConfig, void *, const int *, void **, int, int *);
	F(egl, void *, eglCreateContext, void *, void *, void *, const int *);
	F(egl, unsigned, eglMakeCurrent, void *, void *, void *, void *);
	F(gl, unsigned, glCreateShader, unsigned);
	F(gl, void, glShaderSource, unsigned, int, const char *const *, const int *);
	F(gl, void, glCompileShader, unsigned);
	F(gl, unsigned, glCreateProgram, void);
	F(gl, void, glAttachShader, unsigned, unsigned);
	F(gl, void, glLinkProgram, unsigned);
	F(gl, void, glFinish, void);

	void *dev = gbm_create_device(fd);
	void *d = dev ? eglGetPlatformDisplay(EGL_PLATFORM_GBM, dev, NULL) : NULL, *cfg = NULL, *ctx = NULL;
	static const int want[] = { EGL_SURFACE_TYPE, EGL_WINDOW_BIT, EGL_RENDERABLE_TYPE, EGL_OPENGL_ES2_BIT, EGL_NONE };
	static const int es2[] = { EGL_CONTEXT_CLIENT_VERSION, 2, EGL_NONE };
	int n = 0;

	if (too_late())
		return 0;
	if (!d || !eglInitialize(d, NULL, NULL))
		return 1;
	mark("graphics driver started");
	if (too_late())
		return 0;
	eglBindAPI(EGL_OPENGL_ES_API);
	if (!eglChooseConfig(d, want, &cfg, 1, &n) || n < 1 || !(ctx = eglCreateContext(d, cfg, NULL, es2)) || !eglMakeCurrent(d, NULL, NULL, ctx))
		ok = 0;
	if (ok && !too_late()) { /* one small program: loads the shader compiler or its store */
		static const char *const vs = "attribute vec4 p; void main() { gl_Position = p; }";
		static const char *const fs = "precision mediump float; uniform sampler2D t; void main() { gl_FragColor = texture2D(t, gl_FragCoord.xy); }";
		unsigned v = glCreateShader(GL_VERTEX_SHADER), f = glCreateShader(GL_FRAGMENT_SHADER), p = glCreateProgram();

		glShaderSource(v, 1, &vs, NULL);
		glCompileShader(v);
		glShaderSource(f, 1, &fs, NULL);
		glCompileShader(f);
		glAttachShader(p, v);
		glAttachShader(p, f);
		glLinkProgram(p);
		glFinish();
	}
	if (threaded)
		pthread_join(t, NULL);
	mark(ok ? "screen files in memory" : "no graphics context, files only");
	return !ok;
}

/* ---- card ---- */

/* reads the files of a folder, and of the folders in it down to DEPTH */
static void walk(int at, const char *name, int depth)
{
	int fd = openat(at, name, O_RDONLY | O_DIRECTORY | O_CLOEXEC);
	DIR *d = fd < 0 ? NULL : fdopendir(fd);
	struct dirent *e;

	if (!d) {
		if (fd >= 0)
			close(fd);
		return;
	}
	while ((e = readdir(d))) {
		if (e->d_type == DT_DIR && depth > 0 && strcmp(e->d_name, ".") && strcmp(e->d_name, ".."))
			walk(fd, e->d_name, depth - 1);
		else if (e->d_type == DT_REG)
			take(fd, e->d_name);
	}
	closedir(d);
}

/* The parts of a card's file table and folders that the last start needed, read as blocks of the
 * card. Not by listing the folders: the kernel lets only one program at a time work with a FAT
 * card's folders, so the start scripts would have to wait for every folder that is listed here. */
static void blocks(const char *list)
{
	pid_t p = fork();

	if (!p) {
		execl("/usr/sbin/baseos-prefetch", "baseos-prefetch", "replay", list, (char *)NULL);
		_exit(127);
	}
	if (p > 0)
		waitpid(p, NULL, 0);
}

static int mounted(const char *at)
{
	char line[1024], *start, *end;
	FILE *f = fopen("/proc/mounts", "re");
	int yes = 0;

	if (!f)
		return 0;
	while (!yes && fgets(line, sizeof line, f))
		if ((start = strchr(line, ' ')) && (end = strchr(++start, ' '))) {
			*end = 0;
			yes = !strcmp(start, at);
		}
	fclose(f);
	return yes;
}

static int wait_for(const char *at, int secs)
{
	for (int n = 0; n < secs * 50; n++) {
		if (mounted(at))
			return 1;
		usleep(20000);
	}
	return mounted(at);
}

static int card(const char *sd, int secs)
{
	char second[256];
	int fd;

	if (!wait_for(sd, secs))
		return 1;
	mark("card there");
	fd = open(sd, O_RDONLY | O_DIRECTORY | O_CLOEXEC);
	if (fd >= 0) { /* first what the start scripts read */
		walk(fd, ".userdata/h700/.hooks/boot.d", 0);
		take(fd, ".userdata/shared/newer-programs/list");
		take(fd, ".userdata/shared/newer-programs/files/bin/nextui.elf");
		take(fd, ".userdata/shared/minuisettings.txt");
	}
	blocks("/data/boot-prefetch");
	if (fd >= 0) {
		take(fd, ".system/res/assets@2x.png");
		take(fd, ".system/res/inputs@2x.png");
		close(fd);
	}
	walk(AT_FDCWD, "/data/mesa-shader-cache", 2);
	mark("card's files in memory");
	snprintf(second, sizeof second, "%s/Roms/.card2", sd);
	if (wait_for(second, 4) && access(DONE, F_OK)) {
		blocks("/data/boot-speed/second-card-prefetch");
		mark("second card's folders asked for");
	}
	return 0;
}

/* ---- second card ---- */

/* Which card is in the slot: its own number, set by the maker. DEV is like /dev/mmcblk1p1. */
static int card_id(const char *dev, char id[80])
{
	char path[128];
	const char *name = strrchr(dev, '/');
	int fd, n, len;

	*id = 0;
	if (!name || strncmp(++name, "mmcblk", 6))
		return 0;
	len = 6 + strspn(name + 6, "0123456789");
	snprintf(path, sizeof path, "/sys/class/block/%.*s/device/cid", len, name);
	fd = open(path, O_RDONLY | O_CLOEXEC);
	if (fd < 0)
		return 0;
	n = read(fd, id, 79);
	close(fd);
	if (n < 8)
		return 0;
	id[n] = 0;
	id[strcspn(id, "\n")] = 0;
	return 1;
}

static int second(const char *list, int note)
{
	char dev[128], now[80], then[80] = "", idfile[256];
	unsigned long long off, len;
	int fd, n;
	FILE *f = fopen(list, "re");

	snprintf(idfile, sizeof idfile, "%s.card", list);
	if (!f || fscanf(f, "%127s %llu %llu", dev, &off, &len) != 3 || !card_id(dev, now))
		return 1;
	if (note) {
		fd = open(idfile, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0644);
		return fd < 0 || write(fd, now, strlen(now)) < 0;
	}
	fd = open(idfile, O_RDONLY | O_CLOEXEC);
	if (fd >= 0) {
		n = read(fd, then, sizeof then - 1);
		close(fd);
		then[n > 0 ? n : 0] = 0;
	}
	if (strcmp(now, then)) {
		mark("another second card, its folders are read as the menu asks");
		return 1;
	}
	fd = open(dev, O_RDONLY | O_CLOEXEC);
	if (fd < 0)
		return 1;
	do {
		budget -= len; /* a list that has grown out of hand must not keep the card busy */
		readahead(fd, off, len);
	} while (budget > 16 << 20 && fscanf(f, "%127s %llu %llu", dev, &off, &len) == 3);
	mark("second card's folders asked for");
	return 0;
}

static int again(const char *dev, const char *at)
{
	int fd = open(dev, O_RDONLY | O_CLOEXEC);
	DIR *d = opendir(at), *in;
	struct dirent *e;

	if (fd < 0 || !d)
		return 1;
	posix_fadvise(fd, 0, 0, POSIX_FADV_DONTNEED);
	while ((e = readdir(d))) {
		int f = *e->d_name == '.' ? -1 : openat(dirfd(d), e->d_name, O_RDONLY | O_DIRECTORY | O_CLOEXEC);

		if (f < 0 || !(in = fdopendir(f)))
			continue;
		while (readdir(in))
			;
		closedir(in);
	}
	return 0;
}

int main(int argc, char **argv)
{
	if (argc >= 2 && !strcmp(argv[1], "start"))
		return start();
	if (argc >= 2 && !strcmp(argv[1], "screen"))
		_exit(screen()); /* nothing to tidy up: leaving is faster */
	if (argc >= 3 && !strcmp(argv[1], "card"))
		return card(argv[2], argc > 3 ? (argv[3][0] - '0') : 9);
	if (argc >= 3 && !strcmp(argv[1], "second"))
		return second(argv[2], 0);
	if (argc >= 4 && !strcmp(argv[1], "again"))
		return again(argv[2], argv[3]);
	if (argc >= 3 && !strcmp(argv[1], "note"))
		return second(argv[2], 1);
	fprintf(stderr, "usage: menu-warm start | screen | card SD [SECS] | second LIST | again DEV AT | note LIST\n");
	return 2;
}
