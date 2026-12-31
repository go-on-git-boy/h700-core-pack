#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Writes updater/cores.txt, the list that the handheld's Core Updater reads. Run it after the zips in
downloads/ change (needs the whole git history, for the builds of earlier releases).

One line per core:  core|release|sha256 of the core|zip|sha256 of the zip|older|same
older: builds the app may replace (our earlier releases, and updater/stock.txt).
same:  other builds of this release (updater/same.txt). Anything else on a card is left alone."""
import hashlib, io, os, re, subprocess, zipfile
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
git = lambda *a: subprocess.run(['git', *a], check=True, capture_output=True).stdout
sha = lambda b: hashlib.sha256(b).hexdigest()

def cores_in(data):
    z = zipfile.ZipFile(io.BytesIO(data))
    for n in z.namelist():
        if n.endswith('_h700_libretro.so'):
            yield n.rsplit('/', 1)[-1][:-len('_h700_libretro.so')], sha(z.read(n))

def release(name):
    return int(re.search(r'-(\d+)\.zip$', name).group(1))

now = {}   # core: (release, so, zip, zip sha)
for f in os.listdir('downloads'):
    if not re.match(r'h700-.*-\d+\.zip$', f):
        continue
    data = open('downloads/' + f, 'rb').read()
    for core, so in cores_in(data):
        if core not in now or release(f) > now[core][0]:
            now[core] = (release(f), so, f, sha(data))

older = {}
seen = set()
for line in git('log', '--raw', '--no-abbrev', '--format=', '--', 'downloads').decode().splitlines():
    m = re.match(r':\d+ \d+ \w+ (\w+) \w\t(downloads/h700-.*\.zip)$', line)
    if m and m.group(1).strip('0') and m.group(1) not in seen:
        seen.add(m.group(1))
        for core, so in cores_in(git('cat-file', 'blob', m.group(1))):
            older.setdefault(core, set()).add(so)

def extra(name):
    out = {}
    for line in open('updater/' + name):
        if line.strip() and not line.startswith('#'):
            core, s = line.split()
            out.setdefault(core, set()).add(s)
    return out
stock, same = extra('stock.txt'), extra('same.txt')

with open('updater/cores.txt', 'w') as out:
    for core, (rel, so, name, zsha) in sorted(now.items()):
        old = (older.get(core, set()) | stock.get(core, set())) - {so}
        old = {s for s in old if not any(s.startswith(p) for p in same.get(core, ()))}
        out.write('|'.join([core, str(rel), so, name, zsha, ','.join(sorted(old)), ','.join(sorted(same.get(core, ())))]) + '\n')
print(len(now), 'cores')
