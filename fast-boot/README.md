# Fast start for the RG35XX SP (28 Dec 2026)

For the new system (BaseOS 2, kernel 7.3.1-baseos2+) only. Two parts that work alone or together:

- `package/`: goes on the handheld, no new system image. Installs over the faster start of 27 Dec.
- `system-image/`: changes to three start scripts, for the next system image build.

**Not run on an RG yet.** Everything below marked "emulator" comes from a virtual RG on a computer: good for
"does it work" and "is it sooner than before", not for how many seconds the RG will take.

## What the RG's own logs say (27 and 28 Dec, clean restarts)

| Step | Ours, seconds | PaperPlane |
| --- | --- | --- |
| Boot loader | 1.1 | 0.8 to 0.9 (their figure) |
| Kernel and first stage | 0.3 | in the 0.7 below |
| System scripts (rcS) | 0.8 | a few lines |
| Until the menu's launcher runs | 0.8 to 1.2 | none, the menu is started directly |
| Launcher, hooks, second card | 0.45 | after the first picture |
| Menu program until it empties the screen | about 1.9 | none, no graphics driver for the first picture |
| Menu program until the menu is drawn | about 0.85 | |
| **From power-on to the menu** | **about 6.7** | **1.5 to 1.6 (their figure, RG SP, not checked)** |

The 5.7 s in `boot-times.txt` ("frontend frame") is the moment the menu program replaces the logo with an EMPTY
screen. The menu's own log of 27 Dec has its first picture 0.85 s after its screen was ready. After a reset
or a power cut the card repair adds 2 to 4 s more; that repair stays as it is.

PaperPlane is quick because (1) its first menu picture is drawn by the processor straight to the screen, the
graphics driver comes later, (2) everything else starts after that picture, (3) full processor clock from the
kernel on. This package does (2) and (3). (1) is a different menu program, see "What is left".

## What the parts do

| Part | What | Real gain or only looks quicker |
| --- | --- | --- |
| always on | Our own launcher does the same as NextUI's with far fewer programs started; the second card and the newer menu program are prepared beside it | real |
| `clock` | Full processor clock from the first script until the menu is ready. The menu goes back to automatic by itself | real |
| `quiet` | Battery logger, Wi-Fi, Bluetooth, sound watcher, background hooks, the other newer programs: after the first menu picture (8 s at most). Wi-Fi is therefore up a little later than before | real for the menu |
| `ahead` | Reads the graphics driver, the menu's files and the cards' folder lists into memory beside the scripts | real if the card is what the menu waits for; the RG has to show it |
| `system-image/` | The same idea in rcS: time zone, settings, message bus, zram, SSH, logs and radio drivers beside or after the menu; no waiting for the card to finish writing | real |

Nothing here only shows something sooner. No feature is left out.

## Emulator, 5 starts each, middle value (seconds since Linux started)

| | Menu program starts | Its window is open |
| --- | --- | --- |
| Before (27 Dec faster start) | 2.94 | 3.43 |
| `package/` | 2.38 | 2.69 |
| `package/` and `system-image/` | 2.24 | 2.49 |

After that point the emulator draws without a graphics chip, so its later times mean nothing for the RG.

## Install
1. Copy `package/` to the handheld, `sh install.sh`, restart.
2. Other parts: `sh install.sh "clock quiet"` (any of clock, ahead, quiet).
3. Way back: `sh undo.sh`, from the next start on.

It refuses if the faster start of 27 Dec is missing, or if `frontend-wrap` is another version than it knows.
`system-image/start-scripts.patch` is against the scripts in system image 99ceb28b (`patch -p1` in the root
folder); the finished files are beside it. It works with and without the package; without it, what waits for the menu starts after six seconds. The kernel is not touched.

## When a start fails
- Two starts in a row without a lasting menu: the package switches itself back to the 27 Dec start.
- The newer-programs and system checks (two and three starts) work as before.
- Launcher or common script in another version: this start runs the old way and says so in `boot-times.txt`.
- A damaged helper file: the menu is started again without it.

## Please measure on the RG
Every start adds a block to `.userdata/h700/logs/boot-times.txt`; the lines "menu:" are new. For each row three
restarts and one cold start, menu on screen for 20 s before the next.

| Run | Set with |
| --- | --- |
| A | as it is now |
| B | `sh install.sh` |
| C | `sh install.sh "clock quiet"` (is `ahead` worth it?) |
| D | B with the new system image |
| E | B, once, with `measure/menu-profile.so` copied to `/data/boot-speed/`; then take `/run/menu-profile.txt` before switching off, and delete the copy |

- "menu: screen emptied" is what "frontend frame" meant so far. **"menu: first picture of the menu" is the number that counts.** Add 1.1 s for the time before Linux.
- E shows what the 1.84 s of opening the screen consists of (computing, or waiting for card or graphics chip).
- Check once: games of both cards listed, clock and time zone right, volume and brightness keys, Wi-Fi and Bluetooth come up, light settings, a game opens as the first thing after the start, switch off is clean (`last-card-repair` stays unchanged), charger start, MENU held at switch-on.

## Checked in the emulator
Install, other parts, undo; menu drawn (looked at a picture of it); a program opened as the first thing gets the newer minarch;
counters go back to zero; second card listed; switching off lets go of both partitions; broken menu program:
back to the 27 Dec start at the third start; damaged helper files; launcher in another version.
battery logger runs again; a start by plugging in the charger switches off again.
Not checked there: sound, Wi-Fi, Bluetooth, lights, MENU held, TV, power use, real times.

## What is left to PaperPlane
- The boot loader (0.2 to 0.3 s). Ours stays, as decided on 26 Dec.
- The graphics driver (up to 1.84 s). To go under it, the first menu picture has to be drawn without the graphics chip and
  the usual menu take over behind it. That is a change inside the menu program, and still to be decided.
- Showing a stored picture of the last menu at about 1.5 s is possible too, but would only look quicker.

## Findings worth keeping
- The kernel lets one program at a time into the folders of a FAT card. Listing folders ahead of the menu therefore holds up the
  start scripts; reading the same blocks from the card doesn't (`baseos-prefetch replay`).
- A write to /data waits while an earlier `sync` is still running. No start script should write there in the foreground.
- SDL opens the graphics driver only once; there is no double start to save.

## Sources and licenses
`launch.fast.sh` and `common.fast.sh` are changed copies of NextUI's launcher scripts (pvaibhav/NextUI, PolyForm Noncommercial 1.0.0, see
its NOTICE, both in `licenses/`); `system-image/` are changed copies of BaseOS 2's scripts (pvaibhav/baseos, MIT). The helpers in `source/` are new. The license texts are in `licenses/`; `emulator-check/` holds the scripts of the emulator runs.
PaperPlaneOS (GPL-3.0) was read to learn the order of its start; no code of it is in here.

Build: `aarch64-linux-gnu-gcc -O2 -s -o menu-warm menu-warm.c`; `… -shared -fPIC -s -o menu-start.so menu-start.c` (same for menu-profile). Needs glibc 2.34 or newer.
