/* menu-profile.so: for one measuring start only. Copy it to /data/boot-speed/ and restart; delete it
 * afterwards. Notes every 4 ms of processor time where the menu program is, for its first 8 seconds,
 * and writes that to /run/menu-profile.txt: its memory map, then "S milliseconds pc lr" lines.
 * Few samples in a slow step mean that it waits (for the card or the graphics chip), many that it computes. */
#define _GNU_SOURCE
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <sys/time.h>
#include <time.h>
#include <ucontext.h>
#include <unistd.h>

#define MOST 4000
static unsigned long at[MOST][3];
static int count;

static void sample(int sig, siginfo_t *info, void *context)
{
	int i = __atomic_fetch_add(&count, 1, __ATOMIC_RELAXED);
	ucontext_t *u = context;
	struct timespec t;

	(void)sig, (void)info;
	if (i >= MOST)
		return;
	clock_gettime(CLOCK_BOOTTIME, &t);
	at[i][0] = t.tv_sec * 1000 + t.tv_nsec / 1000000;
	at[i][1] = u->uc_mcontext.pc;
	at[i][2] = u->uc_mcontext.regs[30];
}

static void *finish(void *unused)
{
	struct itimerval off = { { 0, 0 }, { 0, 0 } };
	char line[512];

	sleep(8);
	setitimer(ITIMER_PROF, &off, NULL);
	FILE *out = fopen("/run/menu-profile.txt", "w"), *maps = fopen("/proc/self/maps", "r");
	while (out && maps && fgets(line, sizeof line, maps))
		fputs(line, out);
	for (int i = 0; out && i < count && i < MOST; i++)
		fprintf(out, "S %lu %lx %lx\n", at[i][0], at[i][1], at[i][2]);
	if (out)
		fclose(out);
	if (maps)
		fclose(maps);
	return unused;
}

__attribute__((constructor)) static void begin(void)
{
	struct sigaction a = { .sa_sigaction = sample, .sa_flags = SA_SIGINFO | SA_RESTART };
	struct itimerval every = { { 0, 1000 }, { 0, 1000 } };
	pthread_t t;

	if (pthread_create(&t, NULL, finish, NULL) || sigaction(SIGPROF, &a, NULL))
		return;
	setitimer(ITIMER_PROF, &every, NULL);
}
