/* Extra features of the H700 mGBA core. PolyForm Noncommercial 1.0.0, see LICENSE.txt.
 * On real hardware and in other emulators h700_found() is 0: keep a normal path. */
#ifndef H700_H
#define H700_H
#include <stdint.h>

#define H700_REG(off) (*(volatile uint16_t*) (0x04FFF7C0 + (off)))
#define H700_MAGIC0   H700_REG(0x00)  /* 0x4741 */
#define H700_MAGIC1   H700_REG(0x02)  /* 0x4354 */
#define H700_VERSION  H700_REG(0x04)
#define H700_FEATURES H700_REG(0x06)
#define H700_ENABLE   H700_REG(0x08)
#define H700_CLOCK    H700_REG(0x0A)  /* 100 to 200 percent */
#define H700_CMD      H700_REG(0x0C)
#define H700_STATUS   H700_REG(0x0E)
#define H700_ARG(n)    H700_REG(0x10 + 2 * (n))
#define H700_RESULT(n) H700_REG(0x18 + 2 * (n))

enum { /* FEATURES and ENABLE bits */
	H700_HAS_CLOCK = 1, H700_HAS_ART = 2, H700_HAS_LINK = 16, H700_HAS_BOARD = 256,
	H700_HAS_FLAT = 512, H700_HAS_DATE = 1024
};
enum { /* commands */
	H700_ART_SHOW = 1, H700_ART_HIDE = 2,
	H700_LINK_SEND = 6, H700_LINK_RECV = 7, H700_LINK_HOST = 8, H700_LINK_JOIN = 9,
	H700_LINK_LIST = 10, H700_LINK_STATUS = 11, H700_LINK_CLOSE = 12,
	H700_BOARD_CARD = 13, H700_BOARD_CLEAR = 14, H700_FLAT_ART = 15, H700_FLAT_CLEAR = 16,
	H700_CLOCK_READ = 17
};
enum { H700_IDLE = 0, H700_BUSY = 1, H700_DONE = 2, H700_FAILED = 3 };

static inline int h700_found(void) { return H700_MAGIC0 == 0x4741 && H700_MAGIC1 == 0x4354; }

static inline int h700_cmd(int command, int a0, int a1, int a2, int a3) {
	H700_ARG(0) = a0; H700_ARG(1) = a1; H700_ARG(2) = a2; H700_ARG(3) = a3;
	H700_CMD = command;
	return H700_STATUS;
}

/* Run the game's processor faster: 100 to 200 percent. Picture and sound keep their speed. */
static inline void h700_clock(int percent) {
	H700_ENABLE = H700_ENABLE | H700_HAS_CLOCK;
	H700_CLOCK = percent;
}

/* Position and size are GBA screen pixels. bg is the background the picture lies on. */
static inline int h700_art_show(int id, int x, int y, int w, int h, int bg) {
	return h700_cmd(H700_ART_SHOW, id, x | y << 8, w | h << 8, bg);
}
static inline int h700_art_zoom(int id, int x, int y, int w, int h, int bg) {
	return h700_cmd(H700_ART_SHOW, id, x | y << 8, w | h << 8, bg | 3 << 2);
}
/* bg: 0-3 a background, 4-7 sprites of priority 0-3 */
static inline int h700_flat_art(int slot, int id, int x, int y, int w, int h, int bg) {
	return h700_cmd(H700_FLAT_ART, id, x | y << 8, w | h << 8, slot | bg << 8);
}
/* x, y, w, h are pixels of BG2's 256 x 256 plane, not of the screen. */
static inline int h700_board_card(int slot, int id, int x, int y, int w, int h) {
	return h700_cmd(H700_BOARD_CARD, id, x | y << 8, w | h << 8, slot | 2 << 8);
}

struct h700_date { int year, month, day, hour, minute, second, weekday; }; /* weekday 0 = Sunday */
static inline int h700_date(struct h700_date* d) {
	if (h700_cmd(H700_CLOCK_READ, 0, 0, 0, 0) != H700_DONE) {
		return 0;
	}
	d->year = H700_RESULT(0);
	d->month = H700_RESULT(1) & 255; d->day = H700_RESULT(1) >> 8;
	d->hour = H700_RESULT(2) & 255; d->minute = H700_RESULT(2) >> 8;
	d->second = H700_RESULT(3) & 255; d->weekday = H700_RESULT(3) >> 8;
	return 1;
}
#endif
