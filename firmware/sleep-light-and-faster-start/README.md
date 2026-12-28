# Sleep light and faster start for the RG35XX SP (27 Dec 2026)
For the new system (kernel 7.3.1-baseos2+) only. One package, no change to the system image or to nextui, minarch or settings.

## Install
1. The fixed package 1 (`boot-speed-20261226/package-1`, `sh install.sh first`) has to be on the handheld already. The old one works too.
2. Copy `package/` to the handheld and run `sh install.sh`. The light works at once, the faster start from the next start (one restart).
3. Only one of the two: `sh install.sh light`, or `sh faster-start/install.sh`.

Way back for both: `sh undo.sh`. If two starts in a row are cut short, each part leaves itself out.
With another kernel the light refuses to install and has to be built again (`source/build.sh`). The faster start doesn't depend on the kernel.
If package 1 is installed again later, run `sh faster-start/install.sh` after it.

## Sleep light
Choices are in Tools > LED Control > Sleep light. LED Control's own menu is unchanged under "Lights while it's on".

| Row | Choices (first = set after installing) |
| --- | --- |
| Look | Breathe, Breathe slowly, Short flash, Steady dim, Off |
| Brightness | Normal, Low, High |
| Long sleep | Same light, Steady dim, Dark |
| Show it now | 8 seconds of the chosen light |

"Same light" keeps the handheld out of its deepest sleep, because nothing can move the light there. It does that with
`/data/no-deep-sleep` (only while asleep with this choice, and only its own file). The other two choices allow deep sleep.
Battery, ESTIMATES: the light itself under 0.1% an hour. "Same light" about 1.5 to 3% an hour. The other two about 1.2% an hour,
which is what the handheld's own deep-sleep log shows (58% to 49% in 26401 s).

How: the light's pin (PI12) is also a dimmer output of the chip. A small driver moves it from a timer that keeps running in sleep.
A 9 KB program switches it on when keymon.elf is stopped, which every program does before it sleeps.

## Faster start
Package 1 brought the menu from 8.2 to 5.8 s, but the start scripts still held it up for 1.4 to 2.1 s (boot-times.txt).
Cause: NextUI's run_hooks.sh also waits for the scripts that run in the background. `6-battery-reading.sh` sleeps in steps of a
whole second until `5-battery.sh` is done, and that one writes out both cards twice.
Now the menu doesn't wait for background scripts at a start. `*.sync.sh` scripts and the ones around a game are still waited for.
Two waits for the card (tries counters) also moved to the background. `/run/boot-times` now names each start script.
Side effect: for the first second or two the menu can show the power chip's own battery percentage.
Patch: `start-time/on-top-of-package-1.patch`. Same changes for later versions of the files: `start-time/faster-hooks.py FILE...`

## Tested on a computer only
- The driver loads in the exact kernel of the handheld (in an emulator), takes its modes, goes on in light sleep and doesn't wake it.
- On an emulated board of the same maker: timing of all looks, off after waking.
- Program 17 of 17 checks, package 17 of 17, faster start's install and undo 7 of 7. All scripts pass the handheld's own shell check.
- Start scripts with the card's real scripts and stand-in programs: menu held up 1.02 s before, 0.02 s after.

## Only the handheld can show
1. `dmesg | grep sleep-light` after installing, and the last line of `.userdata/h700/logs/sleep-light.txt` ("running").
2. Screenshots of LED Control: first list, Sleep light, each choice list.
3. Show it now with each look: does the light really dim? Then a 1 minute sleep: it breathes, wakes with one press, goes back to normal.
   SHORT SLEEPS ONLY until the screen switch-off fix is checked (`screen-20261224/fix/HANDOFF.md`).
4. Long sleep on Steady dim: 5 minutes, then `dmesg | grep sleep-light`. A line "no power cut possible" names what keeps deep sleep from
   cutting the power.
5. Three starts: `.userdata/h700/logs/boot-times.txt`, hooks to hooks-done. Battery percentage and battery log.txt as before.

## Open firmware faults
| Fault | State | What is missing |
| --- | --- | --- |
| Screen may charge up in long sleeps | fix installed, never checked | short sleep, look at the screen, log; then with a TV plugged in |
| Deep sleep never cuts the power | cause unknown | step 4 above names it |
| Faster start switches itself off | fixed by the firmware project | their install |
| Same check in the system's rcS | fixed in source | next system image |
| Battery stops at 86 to 87%, then jumps to 100% | battery data installed later | one full charge and one discharge log |
| Charging current above Anbernic's setting | battery entry missing in the device tree | the owner's choice of the limit, then a new image |
| Lights switched off come back after sleep or a restart | never checked | one sleep and one restart with the lights off |
| TV: volume keys, picture edges, sleep | never checked | a TV |
| 0.7 s speaker wait | fix built (package 2) | trip to the old system, and the sound judged by ear |
| Slow start after an unclean switch-off (about 2 s) | normal card repair | nothing, switch off the normal way |
| Three layout faults in the menu | fixed in source | goes with the menu work |
