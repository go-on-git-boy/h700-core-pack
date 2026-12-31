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

# the short names, from the table in PURCORE.md
SHORT = {d: n for n, d in re.findall(r'(?m)^\| \*\*(P[^*]+)\*\* .*\(cores/([^/]+)/README\.md\) \|$', open('PURCORE.md').read())}

def short_title(d):
    def f(s):
        head, rest = s.split('\n', 1)
        tag = ' (%s)' % SHORT[d]
        return (head if head.endswith(tag) else head + tag) + '\n' + rest
    return f

def rows(s):
    def row(m):
        label, d = m[1], m[2]
        if d not in SHORT or label.startswith(SHORT[d]): return m[0]
        new = SHORT[d] if SHORT[d].endswith(' ' + label) else SHORT[d] + ' · ' + label
        return '<br>[%s](cores/%s/README.md)' % (new, d)
    return re.sub(r'<br>\[([^\]]+)\]\(cores/([^/)]+)/README\.md\)', row, s)

for d in SHORT: change('cores/%s/README.md' % d, short_title(d))
change('README.md', rows)

NOTE = ('**PurCore** is the name of our builds. "mGBA, PurCore build" is the one from this pack; the mGBA that comes '
        'with your firmware is the standard one. The emulators and their credits are those of their makers. Each has a '
        '[short name](PURCORE.md), such as PGBA. [All downloads by short name](downloads/README.md).\n\n')

def main_page(s):
    s = s.replace('# H700 core pack\n', '# PurCore: the H700 core pack\n', 1)
    s = re.sub(r'(?m)^\*\*PurCore\*\* is the name of our builds\..*\n\n', '', s)
    if NOTE not in s: s = s.replace('## Cores\n', NOTE + '## Cores\n', 1)
    return s
change('README.md', main_page)

for p, after in (('RESULTS.md', '# Results of every core'), ('SCORES.md', '# Scores'), ('CORE-INFO.md', '# License, BIOS and size of every core')):
    change(p, lambda s: s.replace(after + '\n', '# %s (PurCore)\n' % after[2:], 1) if '(PurCore)' not in s.split('\n')[0] else s)
change('docs/index.html', lambda s: s.replace('H700 cores and PurMark', 'PurCore builds and PurMark'))

# downloads/README.md: what each zip is, by short name (GitHub shows it on the downloads folder)
main = open('README.md').read()
got = {}
for line in main.split('\n'):
    m = re.search(r'\(cores/([^/)]+)/README\.md\) \|', line)
    z = re.search(r'/downloads/(h700-[^)]+\.zip)\)', line)
    if m and z: got[m[1]] = z[1]
lines = ['# Downloads by short name', '', '[Back to the main page](../README.md)', '',
         '| Short name | System | Download |', '|---|---|---|']
for d, n in sorted(SHORT.items(), key=lambda x: x[1][1:].lower()):
    system = open('cores/%s/README.md' % d).readline()[2:].split(': ')[0]
    link = '[%s](%s)' % (got[d], got[d]) if d in got else '[build it yourself](../cores/%s/README.md)' % d
    lines.append('| **%s** | %s | %s |' % (n, system, link))
open('downloads/README.md', 'w').write('\n'.join(lines) + '\n')
