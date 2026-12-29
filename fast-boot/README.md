# Fast start for the RG35XX SP, version 2 with the parts `second` and `picture` (28 Dec 2026)

Version 1 (branch `fast-boot`, commit 1e7c0a8) is the one with runs A to E. This version adds two parts,
both OFF unless named: `second` (the one that matters, see "What the RG said") and `picture`. Recommended to try: `sh install.sh "clock quiet second"`.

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
kernel on. This package does (2) and (3). (1) is the part `picture`.

## What the RG said to version 1 (28 Dec, 10:29 to 10:39 PM, seconds since Linux started)

| Run | Screen emptied | Menu drawn |
| --- | --- | --- |
| A, as before | 5.19, 4.82, 4.71 | not recorded |
| B, clock ahead quiet | 2.81, 4.43, 2.85 | 4.79, 5.60, 4.89 |
| C, clock quiet | 2.79, 3.23, 4.32 | 4.82, 5.21, 5.22 |

- The graphics driver is open about half a second after the menu program starts. The 1.84 s in the table above was the driver plus waiting.
- Between "buttons ready" (2.9) and the first picture (4.8) the menu opens every system's folder, first on the main card, then in
  `Roms/.card2`. By the profile of run E nearly all of that time goes into opening the folders of the SECOND card, single ones 0.3 to 0.5 s.
- `ahead` read those folders too, but only after everything of the main card, so it came too late (4.05 to 5.05). No gain from it shows in B against C.

## What the parts do

| Part | What | Real gain or only looks quicker |
| --- | --- | --- |
| always on | Our own launcher does the same as NextUI's with far fewer programs started; the second card and the newer menu program are prepared beside it | real |
| `clock` | Full processor clock from the first script until the menu is ready. The menu goes back to automatic by itself | real |
| `quiet` | Battery logger, Wi-Fi, Bluetooth, sound watcher, background hooks, the other newer programs: after the first menu picture (8 s at most). Wi-Fi is therefore up a little later than before | real for the menu |
| `ahead` | Reads the graphics driver, the menu's files and the cards' folder lists into memory beside the scripts | real if the card is what the menu waits for; the RG has to show it |
| `second` | The second card's game folders in a few big reads, right after that card is mounted. Off unless named | real |
| `picture` | The menu's first pictures without the graphics driver, see below. Off unless named | real: it is the menu itself and takes buttons |
| `system-image/` | The same idea in rcS: time zone, settings, message bus, zram, SSH, logs and radio drivers beside or after the menu; no waiting for the card to finish writing | real |

Nothing here only shows something sooner. No feature is left out.

## Emulator, 5 starts each, middle value (seconds since Linux started)

| | Menu program starts | Its window is open |
| --- | --- | --- |
| Before (27 Dec faster start) | 2.94 | 3.43 |
| `package/` | 2.38 | 2.69 |
| `package/` and `system-image/` | 2.24 | 2.49 |

After that point the emulator draws without a graphics chip, so its later times mean nothing for the RG.

## The part `second`: the second card's folders

When a program opens a folder of a FAT card for the first time, the kernel reads all of that folder (it counts what is in it), in pieces of
512 bytes. The menu opens each system's folder at every start. In the emulator, with a second card of 60 systems, three of them with 4,000 games:

| Second card | Reads until the menu is drawn | Of these by the menu |
| --- | --- | --- |
| without the part | 8,249 (4.1 MB) | about 8,100 |
| with it | 208 (6.2 MB) | 3 |

That is the cause as far as the emulator can show it; how much time it saves on the RG has to be measured. Estimate: the menu drawn at about 3.3 to 3.5
instead of 4.8 (about 4.5 s from power-on). The emulator's card is no use for times here: it stops the whole machine while it reads.

- Where the folders are is written down ten seconds after each menu start (`second-card-prefetch`), and once by `install.sh`.
- **It can't show a wrong list of games.** The menu still reads the folders itself. This only puts the card's own data into memory before.
- Another card in the slot: known by the card's own number, then the list isn't used in that start and a new one is made. No second card: nothing
  happens. New games on the card: shown; a moved folder is read the slow way once. At most 24 MB are read.
- In the RG's run S (28/29 Dec, commit b953098) the list had grown to 24 MB, mostly other parts of the card that happened to be in memory. Since then the list is made
  anew once for each card, ten seconds after the menu is there, with the game folders only. Emulator: 6 MB, though 16 MB of other data had been read before.
- exFAT cards work too; they were read in bigger pieces already, so less is gained there.

On the RG, please: **run S**, `sh install.sh "clock quiet second"`, three restarts and one cold start; then **run T**, `"clock quiet second picture"`, the same.
Lines to read: "second card's folders asked for" and "menu: first picture of the menu". Also useful: the size of `/data/boot-speed/second-card-prefetch` in ranges and bytes, and the second card's file system.
By eye: the same games and numbers on the home page as before, also with the second card taken out.

## The part `picture`: the menu before the graphics driver is ready

The menu program draws its pages with the processor anyway. It uses the graphics driver only to lay finished pages over each other
and to show them. `menu-picture.so` sits between the menu program and SDL: it opens the driver on another processor core, shows the
pages itself through the kernel's screen interface meanwhile, and hands everything to the driver between two pictures once it is ready.
The menu program is not changed: no source patch is needed, and it was tried with the menu of the firmware project's update zm
(sha256 7ad5e1a8…, Running tab and Recents). If a later menu uses a drawing call that the part doesn't know, it steps aside and says
which one in `boot-times.txt`.

Emulator, 4 clean starts, seconds since Linux started, all parts on, middle value:

| | Seconds |
| --- | --- |
| Menu program starts | 2.3 |
| **First picture of the menu** | **3.25** |
| A press at that moment shows on the screen | 3.55 (this emulator needs about 0.25 s for each new picture) |
| Graphics driver ready (drawn without a graphics chip there, so no figure for the RG) | 5.0 |

What it can save on the RG: 0.3 to 0.5 s, the time for opening the driver. That is an estimate from the RG's runs of version 1, and less than first thought.
It is worth trying only together with `second`; without that the menu waits for the folders all the same.

- **Black flash or mode change:** none in the emulator. The kernel's own log has one mode change per start, that of the logo. The logo
  stays until the first finished page; the empty screen in between is gone. The screen is taken over with the mode it has. The RG's own panel
  still has to confirm it.
- **Look:** the first page is the same, pixel for pixel. With random test pages (moved, faded, coloured, scaled) the difference to the driver is
  at most 4 of 255 steps, from rounding.
- **Buttons:** they work from the first picture. A press shorter than one pass of the menu's own loop can get lost, as in the
  menu without this part.
- **A game or tool opened before the driver is ready:** the menu waits for the driver, hands over, then ends as usual.
- **While the driver isn't ready** pages move with fewer pictures per second, because the processor does the work.

Falls back by itself: a TV is connected, or the screen is not on in the menu's size (not used, noted in `boot-times.txt`); the menu crashes (started again at
once without the part, which stays off as `menu-picture.so.failed` until the next install); damaged file (ignored); driver doesn't open (the menu
goes on without it); two starts without a lasting menu (the whole package goes back to 27 Dec).
It is used for the first menu of a start only.

For run T: the lines to read are
"picture: first picture of the menu", "driver: ready behind the menu" and "handed over" (that one comes with the next change on the screen). By eye: no flash when the
logo goes and none within the next seconds; buttons at once; a game opened at once; sleep and wake; a start with the TV cable in.

## Install
1. Copy `package/` to the handheld, `sh install.sh`, restart.
2. Other parts: `sh install.sh "clock quiet"` (any of clock, ahead, quiet, second, picture).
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
- The graphics driver (about half a second): that is what `picture` is for.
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

Build: `aarch64-linux-gnu-gcc -O2 -s -o menu-warm menu-warm.c`; `… -shared -fPIC -s -o menu-start.so menu-start.c` (same for menu-profile). menu-picture.so: `… -O3 -mcpu=cortex-a53 -shared -fPIC -s -DSDL_VIDEO_DRIVER_KMSDRM=1 -I<SDL 2.28.5 headers> -I<libdrm headers>`. Needs glibc 2.34 or newer.
