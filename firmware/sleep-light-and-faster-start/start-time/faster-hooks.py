#!/usr/bin/env python3
"""faster-hooks.py FILE... : takes the waits that are left before the menu out of package 1's files.

Works on frontend-wrap and on the "newer programs" start script (hook.first.za, hook.first.zb, or the
original), also after other changes to them. Stops if a line isn't there exactly once.

1. frontend-wrap, mode first: NextUI's run_hooks.sh waits at its end for the start scripts that run in the
   background. 6-battery-reading.sh sleeps in steps of one second until 5-battery.sh has finished, and that
   one writes out both cards twice, so the menu waited one to two seconds for the battery. The start scripts
   (boot.d) are no longer waited for; scripts named *.sync.sh still are, and so are those around a game.
   It also writes down when each start script begins.
2. Both note a start on /data and then wait for it to be written. Now that happens in the background.
   In the newer programs script it was a bare "sync", which writes out both cards.
"""
import sys
NOWAIT = r'''# The start scripts that NextUI runs in the background (battery, sleep light) don't hold up the menu
nowait() {
	R="$SD/.system/h700/bin/run_hooks.sh"; C="$RUN/boot-speed.run_hooks.sh"
	[ "$(grep -c '^wait$' "$R" 2>/dev/null)" = 1 ] || { note "$R is another version, left alone"; return; }
	sed -e 's/^wait$/[ "$DIR_NAME" = boot.d ] || wait/' \
		-e 's|^\t\[ -f "$script" \] .. continue$|&\n\t[ "$DIR_NAME" != boot.d ] \|\| { read -r up _ < /proc/uptime; echo "$up ${script##*/}" >> /run/boot-times; }|' "$R" > "$C" &&
		sh -n "$C" 2>/dev/null && chmod 755 "$C" && mount --bind "$C" "$R" && echo "$R" >> "$RUN/boot-speed.bound"
}
'''
EDITS = {
    'hook': [('echo $((tries + 1)) > "$TRIES"; sync\n',
              'echo $((tries + 1)) > "$TRIES"; sync "$TRIES" </dev/null >/dev/null 2>&1 & # only this file, the menu does not wait\n')],
    'wrap': [('echo $((tries + 1)) > "$B/tries"; sync "$B/tries" 2>/dev/null || sync\n',
              'echo $((tries + 1)) > "$B/tries"; sync "$B/tries" </dev/null >/dev/null 2>&1 &\n'),
             ('go() {\n', NOWAIT + 'go() {\n'),
             ('\tif [ "$mode" = first ]; then\n', '\tif [ "$mode" = first ]; then\n\t\tnowait\n')],
}
for path in sys.argv[1:]:
    s = open(path).read()
    kind = 'wrap' if s.split('\n')[1].startswith('# boot-speed:') else 'hook'
    for old, new in EDITS[kind]:
        if s.count(old) != 1:
            sys.exit(f'{path}: expected once, found {s.count(old)} times: {old!r}')
        s = s.replace(old, new)
    open(path, 'w').write(s)
    print(f'{path}: {kind}, {len(EDITS[kind])} changes')
