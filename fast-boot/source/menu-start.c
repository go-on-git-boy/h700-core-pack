/* menu-start.so: loaded into the menu program at its first start after switching on.
 *
 * 1. Writes to /run/boot-times when each part of opening the screen is done (seconds since Linux
 *    started), so that the time inside the menu program can be seen on the handheld.
 * 2. Makes /run/menu-up when the menu's first picture has been handed to the screen: the start
 *    scripts keep everything that the menu doesn't need waiting for that. The first picture of all
 *    is not it: the menu program empties the screen as soon as it is open (the system's own
 *    "frontend frame" note is about that one), and looks for the buttons before it draws the menu.
 *
 * It changes nothing in what the menu does. Everything is passed on to SDL as it came. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define TIMES "/run/boot-times"
#define UP "/run/menu-up"

static void mark(const char *what)
{
	struct timespec t;
	char line[96];
	int fd, n;

	clock_gettime(CLOCK_BOOTTIME, &t);
	n = snprintf(line, sizeof line, "%ld.%02ld menu: %s\n", (long)t.tv_sec, t.tv_nsec / 10000000, what);
	fd = open(TIMES, O_WRONLY | O_APPEND | O_CREAT | O_CLOEXEC, 0644);
	if (fd < 0)
		return;
	if (write(fd, line, n) < 0) { /* only a note */ }
	close(fd);
}

#define BUTTONS 0x200u /* SDL_INIT_JOYSTICK */
static int buttons;

static void *next(const char *name)
{
	void *f = dlsym(RTLD_NEXT, name);

	if (!f)
		_exit(127); /* the launcher then starts the menu again, without this file */
	return f;
}

__attribute__((constructor)) static void loaded(void)
{
	unsetenv("LD_PRELOAD"); /* not for the programs that the menu starts */
	mark("program loaded");
}

int SDL_InitSubSystem(uint32_t flags)
{
	int r = ((int (*)(uint32_t))next("SDL_InitSubSystem"))(flags);
	char s[48];

	if (flags & BUTTONS)
		buttons = 1;
	snprintf(s, sizeof s, flags & BUTTONS ? "buttons ready" : "SDL part 0x%x ready", flags);
	mark(s);
	return r;
}

void *SDL_CreateWindow(const char *title, int x, int y, int w, int h, uint32_t flags)
{
	void *r = ((void *(*)(const char *, int, int, int, int, uint32_t))next("SDL_CreateWindow"))(title, x, y, w, h, flags);

	mark("window open");
	return r;
}

void *SDL_CreateRenderer(void *window, int index, uint32_t flags)
{
	void *r = ((void *(*)(void *, int, uint32_t))next("SDL_CreateRenderer"))(window, index, flags);

	mark("drawing ready");
	return r;
}

void *SDL_GL_CreateContext(void *window)
{
	void *r = ((void *(*)(void *))next("SDL_GL_CreateContext"))(window);

	mark("graphics context ready");
	return r;
}

static void shown(void)
{
	static int count, done;
	int fd;

	if (done)
		return;
	if (!count++)
		mark("screen emptied");
	if (!buttons && count < 30) /* 30: should another version not look for buttons this way */
		return;
	done = 1;
	fd = open(UP, O_WRONLY | O_CREAT | O_CLOEXEC, 0644);
	if (fd >= 0)
		close(fd);
	mark("first picture of the menu");
}

void SDL_GL_SwapWindow(void *window)
{
	static void (*f)(void *);

	if (!f)
		f = (void (*)(void *))next("SDL_GL_SwapWindow");
	f(window);
	shown();
}

void SDL_RenderPresent(void *renderer)
{
	static void (*f)(void *);

	if (!f)
		f = (void (*)(void *))next("SDL_RenderPresent");
	f(renderer);
	shown();
}
