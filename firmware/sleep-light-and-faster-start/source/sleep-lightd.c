/*
 * sleep-lightd: switches the sleep light on when the handheld goes to sleep and off when it wakes.
 *
 * Every program that can go to sleep (menu, games, Settings, tools) stops keymon.elf when the screen
 * goes off and lets it run again on waking, so that is the sign it goes by. No other program changes.
 *
 * sleep-lightd SETTINGS MODULE NODEEP [PROC]
 *   SETTINGS  sleep-light.txt: look=, bright=, long=. Read at every sleep.
 *   MODULE    /sys/module/sleep_light/parameters
 *   NODEEP    file that keeps the system out of deep sleep. Only touched if it is ours.
 */
#include "nolibc.h"

#define OURS "sleep-light\n"

static char look[12], bright[12], longs[12];
static const char *proc = "/proc";

static int load(const char *path, char *buf, int size)
{
	int fd = open(path, O_RDONLY), n;

	if (fd < 0) return -1;
	n = read(fd, buf, size - 1);
	close(fd);
	if (n < 0) return -1;
	buf[n] = 0;
	return n;
}

static int store(const char *path, const char *text, int flags)
{
	int fd = open(path, O_WRONLY | flags, 0644), n;

	if (fd < 0) return -1;
	n = write(fd, text, strlen(text));
	close(fd);
	return n == (int)strlen(text) ? 0 : -1;
}

static void param(const char *dir, const char *name, const char *text)
{
	char path[128];

	snprintf(path, sizeof(path), "%s/%s", dir, name);
	store(path, text, 0);
}

static void take(const char *all, const char *key, char *to, int size, const char *usual)
{
	const char *p = all;
	int k = strlen(key), n = 0;

	while (p && *p) {
		if (!strncmp(p, key, k) && p[k] == '=') {
			for (p += k + 1; *p >= 'a' && *p <= 'z' && n < size - 1; p++) to[n++] = *p;
			break;
		}
		p = strchr(p, '\n');
		if (p) p++;
	}
	to[n] = 0;
	if (!n) strlcpy(to, usual, size);
}

static void settings(const char *path)
{
	char all[256];

	if (load(path, all, sizeof(all)) < 0) all[0] = 0;
	take(all, "look", look, sizeof(look), "breathe");
	take(all, "bright", bright, sizeof(bright), "normal");
	take(all, "long", longs, sizeof(longs), "same");
}

/* State letter of a process, 0 if it is gone or another one. name: must be this program. */
static char state(int pid, const char *name)
{
	char path[64], buf[256], *open_, *close_;

	snprintf(path, sizeof(path), "%s/%d/stat", proc, pid);
	if (load(path, buf, sizeof(buf)) < 0) return 0;
	open_ = strchr(buf, '('); close_ = strrchr(buf, ')');
	if (!open_ || !close_ || close_[1] != ' ') return 0;
	*close_ = 0;
	if (strcmp(open_ + 1, name)) return 0;
	return close_[2];
}

static int find(const char *name)
{
	static char buf[2048] __attribute__((aligned(8)));
	int dir = open(proc, O_RDONLY | O_DIRECTORY), pid = 0, n, at;

	if (dir < 0) return 0;
	while (!pid && (n = getdents64(dir, (void *)buf, sizeof(buf))) > 0)
		for (at = 0; at < n && !pid; at += ((struct linux_dirent64 *)(buf + at))->d_reclen) {
			const char *e = ((struct linux_dirent64 *)(buf + at))->d_name;

			if (*e >= '1' && *e <= '9' && state(atoi(e), name)) pid = atoi(e);
		}
	close(dir);
	return pid;
}

static void deep_sleep(const char *file, int allowed)
{
	char buf[32];
	int there = load(file, buf, sizeof(buf)) >= 0;

	if (allowed && there && !strcmp(buf, OURS)) unlink(file);
	if (!allowed && !there) store(file, OURS, O_CREAT | O_EXCL);
}

int main(int argc, char **argv)
{
	int pid = 0, asleep = 0, wait;

	if (argc < 4) return 2;
	if (argc > 4) proc = argv[4];
	settings(argv[1]);
	deep_sleep(argv[3], !strcmp(look, "off") || strcmp(longs, "same"));
	param(argv[2], "mode", "off");
	for (;;) {
		char s = pid ? state(pid, "keymon.elf") : 0;

		if (!s) {
			pid = find("keymon.elf");
			s = pid ? state(pid, "keymon.elf") : 0;
		}
		if ((s == 'T') != asleep) {
			asleep = s == 'T';
			if (asleep) {
				settings(argv[1]);
				deep_sleep(argv[3], !strcmp(look, "off") || strcmp(longs, "same"));
				param(argv[2], "level", !strcmp(bright, "low") ? "12" : !strcmp(bright, "high") ? "100" : "40");
				param(argv[2], "deep", strcmp(longs, "dark") ? "1" : "0");
				param(argv[2], "mode", look);
			} else
				param(argv[2], "mode", "off");
		}
		wait = asleep ? 200 : s ? 700 : 3000;
		msleep(wait);
	}
}
