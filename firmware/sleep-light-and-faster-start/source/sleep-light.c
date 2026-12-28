// SPDX-License-Identifier: GPL-2.0
/*
 * Sleep light for the RG35XX SP (H700): the power light breathes while the handheld sleeps.
 *
 * The green power light hangs on pin PI12. gpio-leds can only switch it on and off, but the pin is
 * also output 2 of the PWM block, which dims it without the CPU. This module lends the pin to the PWM
 * while the light is on and hands it back afterwards, so gpio-leds never notices.
 *
 * The CPU only sets the next brightness, 25 times a second at most. That has to go on in light sleep
 * (s2idle), where the kernel's own timers stand still, so it comes from Timer 1 of the SoC, which
 * nothing else uses (Linux runs on the CPU timers), with an interrupt that stays on in sleep. It does
 * not wake the system.
 *
 * In deep sleep the CPUs are off or the power is cut. There the light is steady for as long as the SoC
 * keeps its power, or dark (parameter deep).
 *
 * /sys/module/sleep_light/parameters/
 *   mode   off, breathe, slow, flash, steady. Writing it starts or stops the light at once.
 *   level  brightness at the top, 1 to 100
 *   deep   1 = steady in deep sleep, 0 = dark
 *   steps  brightness changes so far (read only)
 */
#include <linux/clk.h>
#include <linux/delay.h>
#include <linux/interrupt.h>
#include <linux/io.h>
#include <linux/module.h>
#include <linux/mutex.h>
#include <linux/of.h>
#include <linux/of_irq.h>
#include <linux/syscore_ops.h>

#include "wave.h"

#ifndef SL_TIMER /* the test builds have them elsewhere */
#define SL_TIMER	0x03009000
#define SL_PWM		0x0300a000
#define SL_PIO		0x0300b000
#define SL_TIMER_NODE	"allwinner,sun50i-h616-timer"
#define SL_PWM_NODE	"allwinner,sun50i-h616-pwm"
#endif
#ifndef SL_RTC
#define SL_RTC		0x07000000
#endif

#define TMR_IRQ_EN	0x00
#define TMR_IRQ_STA	0x04
#define TMR1		BIT(1)
#define TMR1_CTL	0x20
#define TMR1_INTV	0x24
#define TMR_ONESHOT	BIT(7)
#define TMR_OSC24M	(1 << 2)
#define TMR_RELOAD	BIT(1)
#define TMR_EN		BIT(0)

#define PWM_CH		2
#define PWM_PCCR	(0x20 + 4 * (PWM_CH / 2)) /* 24 MHz, not divided: 0 */
#define PCCR_GATE	BIT(4)
#define PWM_PER		0x40
#define PWM_PCR		(0x60 + 0x20 * PWM_CH)
#define PCR_ACT_HIGH	BIT(8)
#define PWM_PPR		(0x64 + 0x20 * PWM_CH)
#define PWM_PERIOD	24000 /* 1 kHz */

#define PI_CFG1		0x124 /* pins PI8 to PI15, four bits each */
#define PI12_MASK	(0xf << 16)
#define PI12_PWM	(0x5 << 16)
#define PI12_OUT	(0x1 << 16)

static DEFINE_MUTEX(lock); /* mode changes */
static void __iomem *tmr, *pwm, *pio, *rtc;
static struct clk *bus;
static int irq;
static enum sl_mode mode;
static unsigned int level = 40, deep = 1, steps, pos;
static bool lit; /* the pin is ours */
static u32 pin_before;

static void set_duty(unsigned int permille)
{
	u32 on = PWM_PERIOD * permille / 1000 * min(level, 100u) / 100;

	writel((PWM_PERIOD - 1) << 16 | on, pwm + PWM_PPR);
}

static void set_pin(u32 function)
{
	unsigned long flags;

	local_irq_save(flags);
	writel((readl(pio + PI_CFG1) & ~PI12_MASK) | function, pio + PI_CFG1);
	local_irq_restore(flags);
}

static void timer_next(unsigned int ms)
{
	writel(0, tmr + TMR1_CTL);
	udelay(1); /* the block needs a few of its own clocks to stop */
	writel(ms * 24000, tmr + TMR1_INTV);
	writel(TMR_ONESHOT | TMR_OSC24M | TMR_RELOAD | TMR_EN, tmr + TMR1_CTL);
}

static void timer_off(void)
{
	writel(readl(tmr + TMR_IRQ_EN) & ~TMR1, tmr + TMR_IRQ_EN);
	writel(0, tmr + TMR1_CTL);
	writel(TMR1, tmr + TMR_IRQ_STA);
}

/* Shows the current step and arms the timer for the next one */
static void show(void)
{
	unsigned int ms = sl_wait(mode, pos);

	set_duty(sl_bright(mode, pos));
	steps++;
	if (!ms)
		return;
	pos = sl_next(mode, pos);
	timer_next(ms);
}

static irqreturn_t tick(int nr, void *data)
{
	if (!(readl(tmr + TMR_IRQ_STA) & TMR1))
		return IRQ_NONE;
	writel(TMR1, tmr + TMR_IRQ_STA);
	if (lit)
		show();
	return IRQ_HANDLED;
}

static void hw_on(void)
{
	writel(0, pwm + PWM_PPR);
	writel((readl(pwm + PWM_PCCR) & ~0x1ff) | PCCR_GATE, pwm + PWM_PCCR);
	writel(PCR_ACT_HIGH, pwm + PWM_PCR);
	set_duty(0);
	writel(readl(pwm + PWM_PER) | BIT(PWM_CH), pwm + PWM_PER);
	set_pin(PI12_PWM);
	writel(TMR1, tmr + TMR_IRQ_STA);
	writel(readl(tmr + TMR_IRQ_EN) | TMR1, tmr + TMR_IRQ_EN);
	show();
}

static void hw_off(void)
{
	timer_off();
	set_pin(pin_before);
	writel(readl(pwm + PWM_PER) & ~BIT(PWM_CH), pwm + PWM_PER);
	writel(readl(pwm + PWM_PCCR) & ~PCCR_GATE, pwm + PWM_PCCR);
}

static int light(enum sl_mode wanted)
{
	int err;

	if (lit) {
		disable_irq(irq);
		lit = false;
		hw_off();
		enable_irq(irq);
		clk_disable_unprepare(bus);
	}
	mode = wanted;
	pos = 0;
	if (mode == SL_OFF)
		return 0;
	err = clk_prepare_enable(bus);
	if (err) {
		mode = SL_OFF;
		return err;
	}
	pin_before = readl(pio + PI_CFG1) & PI12_MASK;
	if (pin_before == PI12_PWM) /* can't be: we gave it back */
		pin_before = PI12_OUT;
	disable_irq(irq);
	lit = true;
	hw_on();
	enable_irq(irq);
	return 0;
}

static int mode_set(const char *val, const struct kernel_param *kp)
{
	int m, err;

	for (m = 0; m < SL_MODES; m++)
		if (sysfs_streq(val, sl_names[m]))
			break;
	if (m == SL_MODES)
		return -EINVAL;
	if (!irq) /* on the insmod line, before init */
		return -EBUSY;
	mutex_lock(&lock);
	err = light(m);
	mutex_unlock(&lock);
	return err;
}

static int mode_get(char *buf, const struct kernel_param *kp)
{
	return sprintf(buf, "%s\n", sl_names[mode]);
}

static const struct kernel_param_ops mode_ops = { .set = mode_set, .get = mode_get };
module_param_cb(mode, &mode_ops, NULL, 0644);
module_param(level, uint, 0644);
module_param(deep, uint, 0644);
module_param(steps, uint, 0444);

/*
 * Only deep sleep comes here, with one CPU left and interrupts off; light sleep doesn't. The timer has
 * to stop or it would end the sleep at once.
 *
 * The boot loader part that cuts the power refuses while a pin interrupt or the RTC alarm is armed.
 * This is the last moment before it looks, so say what is.
 */
static int deep_suspend(void *data)
{
	int bank;

	for (bank = 0; bank < 9; bank++) {
		u32 on = readl(pio + 0x210 + 0x20 * bank);

		if (on)
			pr_info("sleep-light: no power cut possible, pin interrupts P%c %#x\n", 'A' + bank, on);
	}
	if (rtc && readl(rtc + 0x50))
		pr_info("sleep-light: no power cut possible, RTC alarm %#x\n", readl(rtc + 0x50));
	if (lit) {
		timer_off();
		set_duty(deep ? SL_STEADY : 0);
	}
	return 0;
}

static void deep_resume(void *data)
{
	pos = 0;
	if (lit)
		hw_on();
}

static const struct syscore_ops deep_ops = { .suspend = deep_suspend, .resume = deep_resume };
static struct syscore deep_core = { .ops = &deep_ops };

static int __init sleep_light_init(void)
{
	struct device_node *t = of_find_compatible_node(NULL, NULL, SL_TIMER_NODE);
	struct device_node *p = of_find_compatible_node(NULL, NULL, SL_PWM_NODE);
	int nr, err = -ENODEV;

	nr = t ? irq_of_parse_and_map(t, 1) : 0;
	if (!nr || !p)
		goto put;
	bus = of_clk_get_by_name(p, "bus");
	if (IS_ERR(bus)) {
		err = PTR_ERR(bus);
		goto put;
	}
	err = -ENOMEM;
	tmr = ioremap(SL_TIMER, 0xa0);
	pwm = ioremap(SL_PWM, 0x400);
	pio = ioremap(SL_PIO, 0x400);
	rtc = ioremap(SL_RTC, 0x400);
	if (!tmr || !pwm || !pio)
		goto put;
	timer_off();
	err = request_irq(nr, tick, IRQF_NO_SUSPEND | IRQF_NO_THREAD, "sleep-light", &lit);
	if (err)
		goto put;
	register_syscore(&deep_core);
	irq = nr;
	pr_info("sleep-light: ready\n");
put:
	of_node_put(t);
	of_node_put(p);
	return err; /* a failed start leaks its mappings: the kernel has no module unloading anyway */
}
module_init(sleep_light_init);

MODULE_DESCRIPTION("Breathing power light in sleep for the Anbernic RG35XX SP");
MODULE_LICENSE("GPL");
