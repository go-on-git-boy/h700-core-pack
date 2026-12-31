#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Shows the name of our builds, PurCore, on the pages. File names, addresses and the zips stay as they are.
Safe to run again; gen.py runs it last."""
import glob, os, re
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))

def change(path, f):
    s = open(path).read(); t = f(s)
    if t != s: open(path, 'w').write(t)

def title(s):
    head, rest = s.split('\n', 1)
    head = head.replace(' for the H700', ', PurCore build').replace(', the usual core', ', PurCore build of the usual core')
    return head + '\n' + rest

for p in glob.glob('cores/*/README.md'): change(p, title)

NOTE = ('**PurCore** is the name of our builds. "mGBA, PurCore build" is the one from this pack; the mGBA that comes '
        'with your firmware is the standard one. The emulators and their credits are those of their makers.\n\n')

def main_page(s):
    s = s.replace('# H700 core pack\n', '# PurCore: the H700 core pack\n', 1)
    if NOTE not in s: s = s.replace('## Cores\n', NOTE + '## Cores\n', 1)
    return s
change('README.md', main_page)

for p, after in (('RESULTS.md', '# Results of every core'), ('SCORES.md', '# Scores'), ('CORE-INFO.md', '# License, BIOS and size of every core')):
    change(p, lambda s: s.replace(after + '\n', '# %s (PurCore)\n' % after[2:], 1) if '(PurCore)' not in s.split('\n')[0] else s)
change('docs/index.html', lambda s: s.replace('H700 cores and PurMark', 'PurCore builds and PurMark'))
