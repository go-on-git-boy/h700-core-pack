/* Example for every extra of the H700 mGBA core. PolyForm Noncommercial 1.0.0 (../LICENSE.txt). SELECT changes the screen. */
#include "h700.h"

#define R16(a) (*(volatile uint16_t*) (a))
#define DISPCNT R16(0x04000000)
#define VCOUNT  R16(0x04000006)
#define BG0CNT  R16(0x04000008)
#define BG1CNT  R16(0x0400000A)
#define BG2CNT  R16(0x0400000C)
#define KEYS    R16(0x04000130)
#define PAL     ((volatile uint16_t*) 0x05000000)
#define VRAM    ((volatile uint16_t*) 0x06000000)
enum { A = 1, B = 2, SELECT = 4, START = 8, RIGHT = 16, LEFT = 32, UP = 64, DOWN = 128 };

/* 5 x 7 letters, one byte per row */
static const char glyphs[] = " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:-%./";
static const uint8_t font[][7] = {
	{0,0,0,0,0,0,0},
	{14,17,17,31,17,17,17},{30,17,30,17,17,17,30},{14,17,16,16,16,17,14},{30,17,17,17,17,17,30},
	{31,16,30,16,16,16,31},{31,16,30,16,16,16,16},{14,17,16,23,17,17,14},{17,17,31,17,17,17,17},
	{14,4,4,4,4,4,14},{7,2,2,2,2,18,12},{17,18,28,18,17,17,17},{16,16,16,16,16,16,31},
	{17,27,21,17,17,17,17},{17,25,21,19,17,17,17},{14,17,17,17,17,17,14},{30,17,17,30,16,16,16},
	{14,17,17,17,21,18,13},{30,17,17,30,18,17,17},{15,16,14,1,1,1,30},{31,4,4,4,4,4,4},
	{17,17,17,17,17,17,14},{17,17,17,17,17,10,4},{17,17,17,21,21,27,17},{17,10,4,4,4,10,17},
	{17,10,4,4,4,4,4},{31,1,2,4,8,16,31},
	{14,19,21,21,21,25,14},{4,12,4,4,4,4,14},{14,17,1,6,8,16,31},{30,1,1,14,1,1,30},
	{2,6,10,18,31,2,2},{31,16,30,1,1,17,14},{6,8,16,30,17,17,14},{31,1,2,4,8,8,8},
	{14,17,17,14,17,17,14},{14,17,17,15,1,2,12},
	{0,4,0,0,0,4,0},{0,0,0,31,0,0,0},{25,26,2,4,8,11,19},{0,0,0,0,0,0,4},{1,1,2,4,8,16,16},
};

static void vsync(void) { while (VCOUNT >= 160) {} while (VCOUNT < 160) {} }

static void print(int col, int row, const char* s) {
	volatile uint16_t* map = VRAM + 0xF800 / 2 + row * 32 + col; /* BG0, screen block 31 */
	for (; *s; ++s) {
		int i = 0;
		while (glyphs[i] && glyphs[i] != *s) ++i;
		*map++ = glyphs[i] ? i : 0;
	}
}
static void number(int col, int row, int value, int digits) {
	char s[12];
	int i;
	s[digits] = 0;
	for (i = digits - 1; i >= 0; --i) { /* subtraction: no division routine needed */
		int q = 0;
		while (value >= 10) { value -= 10; ++q; }
		s[i] = '0' + value;
		value = q;
	}
	print(col, row, s);
}
static void clear_text(void) { int i; for (i = 0; i < 1024; ++i) VRAM[0xF800 / 2 + i] = 0; }
/* BG1: a grey panel (tile 64) in the given cells, where the pictures go. Without the extras it is what you see. */
static void panel(int col, int row, int w, int h) {
	int x, y;
	for (y = 0; y < h; ++y) for (x = 0; x < w; ++x) VRAM[0xF000 / 2 + (row + y) * 32 + col + x] = 64;
}
static void clear_panels(void) { int i; for (i = 0; i < 1024; ++i) VRAM[0xF000 / 2 + i] = 0; }

static void setup(void) {
	int g, y, x, i;
	for (g = 0; glyphs[g]; ++g) {
		for (y = 0; y < 8; ++y) {
			uint32_t line = 0;
			for (x = 0; x < 5 && y < 7; ++x) if (font[g][y] & (16 >> x)) line |= 1u << (4 * x + 4);
			VRAM[g * 16 + y * 2] = line;
			VRAM[g * 16 + y * 2 + 1] = line >> 16;
		}
	}
	for (i = 0; i < 16; ++i) VRAM[64 * 16 + i] = 0x2222; /* tile 64: solid colour 2 */
	/* BG2 for the board screen: 8 bit tiles at char block 1, 32 x 32 map at screen block 20 */
	for (i = 0; i < 32; ++i) { VRAM[0x4000 / 2 + i] = 0x0303; VRAM[0x4040 / 2 + i] = 0x0404; }
	for (i = 0; i < 512; ++i) {
		int cx = (i & 15) * 2, cy = i >> 4;
		VRAM[0xA000 / 2 + i] = (((cx >> 1) + (cy >> 1)) & 1) ? 0x0101 : 0x0000;
	}
	PAL[0] = 0x2842; PAL[1] = 0x7FFF; PAL[2] = 0x4A52; PAL[3] = 0x1A04; PAL[4] = 0x2AA8;
	BG0CNT = 0 | 31 << 8;
	BG1CNT = 1 | 30 << 8;
	BG2CNT = 2 | 1 << 2 | 0x80 | 20 << 8 | 1 << 14;
}

static int percent; /* (no start-up code copies initial values here) */
static uint16_t link_words[70];
static uint16_t names[8][8]; /* 8 hosts x 16 bytes */

int main(void) {
	static const char* const title[5] = { "1 INFO AND CLOCK", "2 FLAT PICTURES", "3 BIG PICTURE",
	                                      "4 BOARD ON A PLANE", "5 LINK" };
	int screen = 0, previous = -1, held = 0, frame = 0, zoom = 0, role = 0, sent = 0, got = 0;
	percent = 100;
	setup();
	for (;;) {
		vsync();
		++frame;
		int now = ~KEYS & 0x3FF;
		int press = now & ~held;
		held = now;
		if (press & SELECT) screen = screen == 4 ? 0 : screen + 1;
		int found = h700_found();
		int features = found ? H700_FEATURES : 0;

		if (screen != previous) {
			if (found) { h700_cmd(H700_ART_HIDE, 0, 0, 0, 0); h700_cmd(H700_FLAT_CLEAR, 0, 0, 0, 0); h700_cmd(H700_BOARD_CLEAR, 0, 0, 0, 0); }
			clear_text();
			clear_panels();
			DISPCNT = screen == 3 ? 1 | 0x100 | 0x400 : 0x100 | 0x200;
			print(1, 1, title[screen]);
			print(1, 18, "SELECT: NEXT SCREEN");
			if (!found) print(1, 3, "NO EXTRAS HERE");
			if (screen == 1) { int i; for (i = 0; i < 8; ++i) panel(2 + (i & 3) * 7, 4 + (i >> 2) * 6, 6, 4); }
			if (screen == 2) panel(5, 4, 20, 12);
			previous = screen;
			frame = 0;
		}
		if (!found) continue;

		if (screen == 0) {
			struct h700_date d;
			if (press & UP && percent < 200) percent += 10;
			if (press & DOWN && percent > 100) percent -= 10;
			h700_clock(percent); /* every frame: also right again after a saved state */
			print(1, 4, "FEATURES"); number(12, 4, features, 4);
			print(1, 6, "SPEED"); number(12, 6, percent, 3); print(15, 6, "%  UP/DOWN");
			if (h700_date(&d)) {
				print(1, 8, "DATE");
				number(12, 8, d.year, 4); print(16, 8, "-"); number(17, 8, d.month, 2); print(19, 8, "-"); number(20, 8, d.day, 2);
				print(1, 10, "TIME");
				number(12, 10, d.hour, 2); print(14, 10, ":"); number(15, 10, d.minute, 2); print(17, 10, ":"); number(18, 10, d.second, 2);
			}
			if (press & A) H700_ENABLE = H700_ENABLE | H700_HAS_DATE; /* also switches the cartridge clock on */
			print(1, 12, "A: CARTRIDGE CLOCK ON");
		} else if (screen == 1) {
			if (!(features & H700_HAS_FLAT)) { print(1, 3, "NEEDS A PICTURE FILE"); continue; }
			if (!(frame & 63) || frame == 1) { /* asking again is cheap, and brings them back after a saved state */
				int i;
				for (i = 0; i < 8; ++i) h700_flat_art(i, i + 1, 16 + (i & 3) * 56, 32 + (i >> 2) * 48, 48, 32, 1);
			}
		} else if (screen == 2) {
			if (!(features & H700_HAS_ART)) { print(1, 3, "NEEDS A PICTURE FILE"); continue; }
			if (press & A) zoom ^= 1;
			print(1, 16, zoom ? "A: SHOW FULL     " : "A: SHOW STRETCHED");
			if (zoom) h700_art_zoom(1, 40, 32, 160, 96, 1);
			else h700_art_show(1, 40, 32, 160, 96, 1);
		} else if (screen == 3) {
			/* the plane swings in and out; the card pictures follow it */
			int t = frame & 255, s = 0x100 + ((t < 128 ? t : 255 - t) >> 1);
			R16(0x04000020) = s; R16(0x04000022) = 0; R16(0x04000024) = 0; R16(0x04000026) = s;
			*(volatile uint32_t*) 0x04000028 = (128 << 8) - s * 120;
			*(volatile uint32_t*) 0x0400002C = (92 << 8) - s * 80;
			if (!(features & H700_HAS_BOARD)) { print(1, 3, "NEEDS A PICTURE FILE"); continue; }
			if (!(frame & 63) || frame == 1) {
				int i;
				for (i = 0; i < 3; ++i) h700_board_card(i, i + 1, 40 + i * 62, 72, 56, 40);
			}
		} else {
			if (!(features & H700_HAS_LINK)) continue;
			print(1, 3, "A: HOST   B: JOIN");
			if (press & A) { h700_cmd(H700_LINK_HOST, 0, 0, 0, 0); role = 1; }
			if (press & B) role = 2;
			h700_cmd(H700_LINK_STATUS, 0, 0, 0, 0);
			int state = H700_RESULT(0);
			print(1, 5, state == 1 ? "WAITING FOR A GUEST" : state == 2 ? "SEARCHING          " : state == 3 ? "CONNECTED          " : state == 4 ? "LOST               " : "OFF                ");
			if (role == 2 && state != 3 && !(frame & 31)) {
				uint32_t at = (uint32_t) names;
				h700_cmd(H700_LINK_LIST, at, at >> 16, 8, 0);
				if (H700_RESULT(0)) { h700_cmd(H700_LINK_JOIN, 0, 0, 0, 0); role = 3; }
			}
			if (state == 3) {
				uint32_t at = (uint32_t) link_words;
				if (!(frame & 31)) { link_words[0] = ++sent; h700_cmd(H700_LINK_SEND, at, at >> 16, 1, 0); }
				while (h700_cmd(H700_LINK_RECV, at, at >> 16, 70, 0) == H700_DONE && H700_RESULT(0)) got = link_words[0];
				print(1, 7, "SENT"); number(12, 7, sent, 5);
				print(1, 9, "RECEIVED"); number(12, 9, got, 5);
			}
		}
	}
}
