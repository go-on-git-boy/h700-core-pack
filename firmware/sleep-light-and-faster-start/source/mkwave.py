# Makes wave.h: brightness steps of each light pattern, corrected for the eye (gamma 2.2)
import math
def half(n): return [round(1000*((1-math.cos(math.pi*(i+1)/n))/2)**2.2) for i in range(n)]
up=half(40)  # 40 steps
breath=up+up[-2::-1]+[0]
print('''/* Made by mkwave.py. Shared by the module and its test. */
enum sl_mode { SL_OFF, SL_BREATHE, SL_SLOW, SL_FLASH, SL_STEADY_MODE, SL_MODES };
static const char *const sl_names[SL_MODES] = { "off", "breathe", "slow", "flash", "steady" };
#define SL_STEADY 250 /* steady light, in thousandths of the top brightness */
#define SL_STEPS %d
static const unsigned short sl_breath[SL_STEPS] = {'''%len(breath))
for i in range(0,len(breath),12): print('\t'+' '.join('%d,'%x for x in breath[i:i+12]))
print('''};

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
}''')
