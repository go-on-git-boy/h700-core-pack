/* Made by mkwave.py. Shared by the module and its test. */
enum sl_mode { SL_OFF, SL_BREATHE, SL_SLOW, SL_FLASH, SL_STEADY_MODE, SL_MODES };
static const char *const sl_names[SL_MODES] = { "off", "breathe", "slow", "flash", "steady" };
#define SL_STEADY 250 /* steady light, in thousandths of the top brightness */
#define SL_STEPS 80
static const unsigned short sl_breath[SL_STEPS] = {
	0, 0, 0, 0, 1, 2, 3, 6, 9, 15, 22, 31,
	43, 57, 75, 97, 121, 150, 182, 218, 257, 300, 345, 394,
	444, 496, 549, 602, 654, 706, 755, 802, 845, 884, 918, 947,
	970, 987, 997, 1000, 997, 987, 970, 947, 918, 884, 845, 802,
	755, 706, 654, 602, 549, 496, 444, 394, 345, 300, 257, 218,
	182, 150, 121, 97, 75, 57, 43, 31, 22, 15, 9, 6,
	3, 2, 1, 0, 0, 0, 0, 0,
};

/* Brightness of a step in thousandths */
static inline unsigned int sl_bright(enum sl_mode mode, unsigned int pos)
{
	switch (mode) {
	case SL_BREATHE:
	case SL_SLOW:	return sl_breath[pos];
	case SL_FLASH:	return pos ? 0 : 1000;
	case SL_STEADY_MODE: return SL_STEADY;
	default:	return 0;
	}
}

/* How long it lasts in ms, 0 = for good. Breathe: 4 s a round with 0.8 s dark, slow: 8 s with 1.9 s
 * dark, flash: 0.1 s of light every 4 s. */
static inline unsigned int sl_wait(enum sl_mode mode, unsigned int pos)
{
	switch (mode) {
	case SL_BREATHE: return pos == SL_STEPS - 1 ? 840 : 40;
	case SL_SLOW:	return pos == SL_STEPS - 1 ? 1996 : 76;
	case SL_FLASH:	return pos ? 3900 : 100;
	default:	return 0;
	}
}

static inline unsigned int sl_next(enum sl_mode mode, unsigned int pos)
{
	return (pos + 1) % (mode == SL_FLASH ? 2 : SL_STEPS);
}
