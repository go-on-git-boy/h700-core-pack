#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""grade.py: works out the score of every core from docs/scores.json, writes SCORES.md and the block in README.md.

A version of a core ("before", "after", "rg35xxsp") in scores.json has
  runs    10 starts in NextUI's own player, 7 only in a player that can use the graphics chip, 0 doesn't start in NextUI's
          own player. For rg35xxsp only a run on the handheld counts
  loads   calculated load of each scene, all processor cores together, in % of one processor core
  busy    the same for the busiest core only (left out: the same as loads)
  slow    load of the busiest core in the slowest pictures (or, on the handheld, the highest load seen)
  speed   measured speed in %, if there is one
  scene   measured speed of the slowest scene in %, if known
  faults  list of [points, text]
  proof   [check number 0-5, same as the original 0-5, other programs 0 or 3, played by a person 0 or 3, real machine 0 or 4]
  missing list of categories without a number. They get no points, and the total is shown with "at least".
"""
import json, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CATS = [('Runs', 10), ('Faults', 15), ('Speed', 25), ('Stutter', 15), ('Battery', 15), ('Accuracy', 20)]
clip = lambda x, top: max(0, min(top, x))

def grade(v):
    miss = v.get('missing', [])
    busy = v.get('busy', v.get('loads'))
    speeds = [v['speed']] if 'speed' in v else []
    if 'loads' in v and not v.get('measured'):
        # a scene above 100 % takes that much longer
        speeds.append(1e4 * len(busy) / sum(max(100, b) for b in busy))
    assert speeds or 'Speed' in miss, v
    s = min(speeds) if speeds else 0
    p = {}
    p['Runs'] = v['runs']
    p['Faults'] = clip(15 - sum(f[0] for f in v.get('faults', [])), 15)
    p['Speed'] = clip(25 - max(0, 99 - s), 25)
    p['Stutter'] = clip(15 * (125 - v['slow']) / 100, 15) if 'slow' in v else 0
    p['Stutter'] = clip(p['Stutter'] - max(0, 99 - min(v.get('scene', 100), s)), 15)
    p['Battery'] = clip(15 * (150 - sum(v['loads']) / len(v['loads'])) / 150, 15) if 'loads' in v else 0
    p['Accuracy'] = sum(v['proof'])
    for c, _ in CATS:
        if c in miss: p[c] = 0
    p = {c: int(p[c] + 0.5) for c, _ in CATS}
    return p, sum(p.values()), bool(miss)

def cell(v):
    if not v: return '–'
    _, t, m = grade(v)
    return ('at least %d' if m else '%d') % t + ('°' if v.get('older') else '')

INTRO = """# Scores

Every core gets up to 100 points, three times: **before** (the original core), **after** (with our changes), and **after on the RG35XX SP**
(measured on the handheld). The first two are mostly calculated for the handheld's processor and tested on a computer. 100 would be perfect,
and nearly no core can reach it. Points are only given for what was calculated, measured or tested.

"""

RULES = """
## How the points are given

| Category | Points | All points for | Points lost |
|---|---|---|---|
| **Runs** | 10 | starts in NextUI's own player | 3 if it needs a player that can use the graphics chip, all if it doesn't start in NextUI's own |
| **Faults** | 15 | no known fault | 5 for each one that stops something players use, such as saved states, 2 for each small one |
| **Speed** | 25 | 99 % speed or more | 1 for each per cent below 99 |
| **Stutter** | 15 | at most 25 % of a processor core in the heaviest moment | 1.5 for each 10 % more, and 1 for each per cent that the slowest scene is below 99 % speed |
| **Battery** | 15 | no load at all, so nobody gets quite there | 1 for each 10 % of a processor core on average, all cores together |
| **Accuracy** | 20 | see below | what isn't proven gets no points |

Accuracy: 5 points for the right check number in the whole benchmark, 5 for the same pictures and sound as the original (fewer if they differ),
3 for random programs or other games without a difference, 3 for games played on the handheld by a person, 4 for a check against the real
machine. No core here has the last 4 yet, so none can get more than 96 today.

- **A handheld run counts more than a calculation.** If a core was slower there than calculated, the slower number counts in "before" and "after" too.
- The display shows 59.5 pictures a second, so 99 % is full speed for a game with 60.
- A calculation can't see the graphics chip. It comes out lower than the load on the handheld, so "after" can be higher than "after on the RG35XX SP".
- For 3DO, Jaguar, Apple II, BBC Micro and Arduboy only the highest load was noted on the handheld. It counts as the average for "Battery" too,
  so their real score there is a little higher.
- A new version has to earn the points for being played by a person again. That's why the Super Nintendo and mGBA hardly rise.
- The numbers are for our benchmarks, which are heavy on purpose. They don't say how every game runs.
- "Not measured" means that there is no fair number yet. We don't guess one.
"""

def main():
    d = json.load(open(ROOT + '/docs/scores.json'))
    C = d['cores']
    assert {c['core'] for c in C} == set(os.listdir(ROOT + '/cores')), 'scores.json and cores/ differ'
    nm = 'not measured'
    show = lambda v: nm if not v else cell(v)
    key = lambda c: (-(grade(c['rg35xxsp'])[1] if c['rg35xxsp'] and not grade(c['rg35xxsp'])[2] else -1), -grade(c['after'])[1])
    o = INTRO + '| Core | Before | After | After on the RG35XX SP |\n|---|---|---|---|\n'
    for c in sorted(C, key=key):
        o += '| [%s](cores/%s/README.md) | %s | **%s** | **%s** |\n' % (c['name'], c['core'], show(c['before']), show(c['after']), show(c['rg35xxsp']) if c['rg35xxsp'] else 'not run yet')
    if any((c['rg35xxsp'] or {}).get('older') for c in C): o += '\n° the version before, the newest one hasn\'t run there yet.\n'
    o += '\n"At least": a part wasn\'t measured and got no points.\n' + RULES
    o += '\n## Points of every core\n\nIn this order: before / after / after on the RG35XX SP. "–" is not measured.\n\n'
    o += '| Core | ' + ' | '.join('%s (%d)' % x for x in CATS) + ' | Where points are left |\n|' + '---|' * (len(CATS) + 2) + '\n'
    for c in C:
        vs = [c['before'], c['after'], c['rg35xxsp']]
        col = lambda n: ' / '.join('–' if not v or n in v.get('missing', []) else str(grade(v)[0][n]) for v in vs)
        o += '| %s | %s | %s |\n' % (c['name'], ' | '.join(col(n) for n, _ in CATS), c['next'])
    o += '\n## Known faults and where the numbers come from\n'
    for c in C:
        o += '\n**%s**\n\n' % c['name']
        for k, n in (('before', 'Before'), ('after', 'After'), ('rg35xxsp', 'After on the RG35XX SP')):
            v = c[k]
            if v: o += '- %s: %s. Faults: %s.\n' % (n, v['from'], '; '.join('%s (%d)' % (f[1], f[0]) for f in v['faults']) or 'none known')
            else: o += '- %s: %s\n' % (n, c.get('before_why', '') if k == 'before' else 'not run yet.')
    o += '\nThe numbers are in [docs/scores.json](docs/scores.json), and [scripts/grade.py](scripts/grade.py) works out the points. State: %s.\n' % d['date']
    open(ROOT + '/SCORES.md', 'w').write(o)
    both = [c for c in C if c['before'] and not grade(c['before'])[2] and not grade(c['after'])[2]]
    b, a = (sum(grade(c[k])[1] for c in both) / len(both) for k in ('before', 'after'))
    rg = [c for c in C if c['rg35xxsp'] and not grade(c['rg35xxsp'])[2]]
    top = max(rg, key=lambda c: grade(c['rg35xxsp'])[1])
    s = ('**[Scores](SCORES.md)**: every core graded out of 100, before our changes, after them, and after them on the RG35XX SP. '
         'On average the %d cores with both numbers went from %.0f to %.0f. The best one on the handheld is the %s core with %d.' % (len(both), b, a, top['name'].split(',')[0], grade(top['rg35xxsp'])[1]))
    p = ROOT + '/README.md'; t = open(p).read(); A, Z = '<!-- scores -->', '<!-- /scores -->'
    if A in t: t = t[:t.index(A)] + A + '\n' + s + '\n' + t[t.index(Z):]
    else:
        m = '## Tested\n'; assert t.count(m) == 1
        t = t.replace(m, A + '\n' + s + '\n' + Z + '\n\n' + m)
    open(p, 'w').write(t)
    print(s)

if __name__ == '__main__':
    main()
