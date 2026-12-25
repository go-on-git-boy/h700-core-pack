#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""grade.py: works out the score of every core from docs/scores.json, writes SCORES.md, the block and
the score column in README.md, and the score table in every core's page. Run it again after anything that rewrites those pages.

A version of a core ("before", "after", "rg35xxsp") in scores.json has
  before and after use computer numbers only, rg35xxsp uses handheld runs only. One exception: a "before" with "handheld": true.
  There the original was only measured on the handheld, and its score is marked with an H.

  runs    10 starts in NextUI's own player, 7 only in a player that can use the graphics chip, 0 doesn't start in NextUI's
          own player. For rg35xxsp only a run on the handheld counts
  loads   calculated load of each scene, all processor cores together, in % of one processor core
  busy    the same for the busiest core only (left out: the same as loads). If the main part has to wait for its helpers, or does the
          work of two pictures in one, this is the time it really takes, in % of the time there is
  slow    load of the busiest core in the slowest pictures (or, on the handheld, the highest load seen)
  speed   measured speed in %, if there is one
  scene   measured speed of the slowest scene in %, if known
  faults  list of [points, text]
  proof   [check number 0-5, same as the original 0-5, other programs 0 or 3, played by a person 0 or 3, real machine 0 or 4]
  A core with "usual": true isn't changed by us, so it only has rg35xxsp.
  missing list of categories without a number. They get no points, and the total is shown with "at least".
"""
import json, os, re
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
    return ('at least %d' if m else '%d') % t + ('°' if v.get('older') else '') + ('ᴴ' if v.get('handheld') else '')

INTRO = """# Scores

[Back to the main page](README.md) · [Results](RESULTS.md)

Every core gets up to 100 points, three times:

- **Before (PC):** the original core, tested on a computer.
- **After (PC):** the core with our changes, tested on a computer. No number from the handheld is in it.
- **RG35XX SP:** the core with our changes, tested on the handheld itself. No calculated load or speed is in it.

The usual cores, which we didn't change, only have the last one.

On a computer, the load and speed are calculated for the handheld's processor. 100 would be perfect, and nearly no core can reach it.
Points are only given for what was calculated, measured or tested.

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
3 for random programs or other games without a difference, 3 for games played on the handheld by a person (only in the RG35XX SP score), 4 for
a check against the real machine. No core here has the last 4 yet, so none can get more than 93 on a PC and 96 on the handheld today.

- **The PC scores and the RG35XX SP score never share a load or a speed.** So they can differ, and the one from the handheld is the real one.
- If a picture is the same as the original's, and other programs run without a difference, can only be compared on a computer. The RG35XX SP
  score takes those points over from there, and also the known faults.
- ᴴ: the original was only measured on the handheld, there is no PC number for it. It isn't in the average.
- The display shows 59.5 pictures a second, so 99 % is full speed for a game with 60.
- A calculation can't see the graphics chip. It comes out lower than the load on the handheld, so "After (PC)" is often higher than "RG35XX SP".
- For many usual cores, and for 3DO, Jaguar, Apple II, BBC Micro and Arduboy, only the highest load was noted on the handheld. It counts as the average for "Battery" too,
  so their real score there is a little higher.
- The numbers are for our benchmarks, which are heavy on purpose. They don't say how every game runs.
- "Not measured" means that there is no fair number yet. We don't guess one.
"""

HEAD = 'Score'

def column(t, C):
    """Puts the scores into the tables of cores, as the second column. The rows must go on starting with the name and ending with the download."""
    by, out, seen, inside = {c['core']: c for c in C}, [], set(), False
    for l in t.split('\n'):
        if l.startswith('| System and core |'):
            inside = True; new = '| %s |' % HEAD not in l
            if new: l = l.replace('| System and core |', '| System and core | %s |' % HEAD)
        elif not l.startswith('|'): inside = False
        elif inside and l.startswith('|---'):
            if new: l = '|---' + l
        elif inside:
            k = re.search(r'\]\(cores/([^/)]+)/README\.md\) \| ', l); c = by[k.group(1)]; seen.add(c['core'])
            rest = l[k.end():]
            if not new: rest = rest.split(' | ', 1)[1]
            if c.get('usual'): l = l[:k.end()] + '**%s** | ' % re.sub(r'at least (\d+)', r'\1+', cell(c['rg35xxsp'])) + rest
            else: l = l[:k.end()] + '%s / %s / **%s** | ' % tuple(re.sub(r'at least (\d+)', r'\1+', cell(c[x])) for x in ('before', 'after', 'rg35xxsp')) + rest
        out.append(l)
    assert seen == set(by), 'cores without a line in README.md: %s' % (set(by) - seen)
    return '\n'.join(out)

def page(c):
    """The core's own page: a way back, what it brings in one sentence (from RESULTS.md), the table of points, and older parts folded."""
    p = ROOT + '/cores/%s/README.md' % c['core']; t = open(p).read()
    vs = [c['before'], c['after'], c['rg35xxsp']]
    val = lambda v, n: '–' if not v or n in v.get('missing', []) else str(grade(v)[0][n])
    short = re.search(r'^- \*\*[^\n]*?\]\(cores/%s/README\.md\): (.*)$' % re.escape(c['core']), open(ROOT + '/RESULTS.md').read(), re.M)
    assert short, 'no line for %s in RESULTS.md, "In short"' % c['core']
    b = '**In short:** %s\n\n## Score\n\n| Points' % short[1].replace('](cores/', '](../')
    if c.get('usual'):
        b += ' | RG35XX SP |\n|---|---|\n| **Out of 100** | **%s** |\n' % cell(vs[2]) + ''.join('| %s, up to %d | %s |\n' % (n, k, val(vs[2], n)) for n, k in CATS)
        b += '\nThis core was only measured on the handheld, not on a computer.' + (' "At least": a part wasn\'t measured and got no points.' if vs[2].get('missing') else '')
        return put(p, t, b + '\n\nStill to gain: %s [How the points are given](../../SCORES.md).' % c['next'])
    b += ' | Before (PC) | After (PC) | RG35XX SP |\n|---|---|---|---|\n| **Out of 100** | %s | **%s** | **%s** |\n' % tuple(cell(v) for v in vs)
    b += ''.join('| %s, up to %d | %s |\n' % (n, k, ' | '.join(val(v, n) for v in vs)) for n, k in CATS)
    b += '\n"Before" is the original core and "After" is this one, from tests on a computer. "RG35XX SP" is this core tested on the handheld.'
    if not c['rg35xxsp']: b += ' It hasn\'t run there yet.'
    elif c['rg35xxsp'].get('older'): b += ' °: the version before, this one hasn\'t run there yet.'
    if not c['before']: b += ' The original has no fair number yet.'
    elif c['before'].get('handheld'): b += ' ᴴ: the original was only measured on the handheld.'
    if not c['after']: b += ' This version has no number from a computer.'
    if any(v and v.get('missing') for v in vs): b += ' "At least": a part wasn\'t measured and got no points.'
    put(p, t, b + '\n\nStill to gain: %s [How the points are given](../../SCORES.md).' % c['next'])

def put(p, t, b):
    A, Z = '<!-- score -->', '<!-- /score -->'
    if A in t: t = t[:t.index(A)] + A + '\n' + b + '\n' + t[t.index(Z):]
    else:
        m = re.search(r'^\*\*Tested on: .*\n', t, re.M); assert m, p
        t = t[:m.end()] + '\n' + A + '\n' + b + '\n' + Z + '\n' + t[m.end():]
    open(p, 'w').write(tidy(t))

BACK = '[All cores](../../README.md) · [Results](../../RESULTS.md)'
ENDS = ('The file that ran', 'A clean build of what is here', 'The file in the download ran', 'The handheld tests were made', '#', '<')

def tidy(t):
    """Adds the way back below the title, and folds the parts about older versions and about building, so that a page is short on a phone."""
    if BACK not in t: t = t.replace('\n\n', '\n\n' + BACK + '\n\n', 1)
    out, fold = [], False
    for l in t.split('\n'):
        if fold and l.startswith(ENDS):
            while out[-1] == '': out.pop()
            out += ['', '</details>', '']; fold = False
        h = re.match(r'(### (?:Version before|First version|The version before|Older).*|## Build)$', l)
        if h: out += ['<details>', '<summary><b>%s</b></summary>' % l.lstrip('# ')]; fold = True
        else: out.append(l)
    assert not fold
    return '\n'.join(out)

def main():
    d = json.load(open(ROOT + '/docs/scores.json'))
    C = d['cores']
    assert {c['core'] for c in C} == set(os.listdir(ROOT + '/cores')), 'scores.json and cores/ differ'
    for c in C:
        for k in ('before', 'after'):
            v = c[k]
            assert not v or (k == 'before' and v.get('handheld')) or not (v.get('measured') or 'speed' in v or v['proof'][3]), 'PC score with handheld numbers: %s, %s' % (c['core'], k)
        assert not c['rg35xxsp'] or c['rg35xxsp'].get('measured'), 'RG35XX SP score without a handheld run: ' + c['core']
    nm = 'not measured'
    show = lambda v: nm if not v else cell(v)
    key = lambda c: (-(grade(c['rg35xxsp'])[1] if c['rg35xxsp'] and not grade(c['rg35xxsp'])[2] else -1), -(grade(c['after'])[1] if c['after'] else 0))
    o = INTRO + '| Core | Before | After | RG35XX SP |\n|---|---|---|---|\n'
    for c in sorted((c for c in C if not c.get('usual')), key=key):
        o += '| [%s](cores/%s/README.md)<br>%s | %s | **%s** | %s |\n' % (c['name'].split(', ', 1)[0], c['core'], c['name'].split(', ', 1)[1], show(c['before']), show(c['after']), '**%s**' % show(c['rg35xxsp']) if c['rg35xxsp'] else 'not run yet')
    us = sorted((c for c in C if c.get('usual')), key=key)
    if us: o += '\n## Usual cores, not changed by us\n\nOnly measured on the RG35XX SP.\n\n| Core | RG35XX SP |\n|---|---|\n' + ''.join('| [%s](cores/%s/README.md)<br>%s | **%s** |\n' % (c['name'].split(', ', 1)[0], c['core'], c['name'].split(', ', 1)[1], cell(c['rg35xxsp'])) for c in us)
    if any((c['rg35xxsp'] or {}).get('older') for c in C): o += '\n° the version before, the newest one hasn\'t run there yet.\n'
    o += '\n"At least": a part wasn\'t measured and got no points.\n' + RULES
    fold = lambda title: '\n<details>\n<summary><b>%s</b></summary>\n\n' % title
    o += fold('Points of every core in one table') + 'Each core\'s page has its own points too. In this order: before (PC) / after (PC) / RG35XX SP. "–" is not measured.\n\n'
    o += '| Core | ' + ' | '.join('%s (%d)' % x for x in CATS) + ' | Where points are left |\n|' + '---|' * (len(CATS) + 2) + '\n'
    for c in C:
        vs = [c['before'], c['after'], c['rg35xxsp']]
        col = lambda n: ' / '.join('–' if not v or n in v.get('missing', []) else str(grade(v)[0][n]) for v in vs)
        o += '| %s | %s | %s |\n' % (c['name'], ' | '.join(col(n) for n, _ in CATS), c['next'])
    o += '\n</details>\n' + fold('Known faults, and where the numbers come from')
    for c in C:
        o += '**%s**\n\n' % c['name']
        if c.get('usual'):
            v = c['rg35xxsp']; o += '- RG35XX SP: %s. Faults: %s.\n\n' % (v['from'], '; '.join('%s (%d)' % (f[1], f[0]) for f in v['faults']) or 'none known'); continue
        for k, n in (('before', 'Before (on the handheld)' if (c['before'] or {}).get('handheld') else 'Before (PC)'), ('after', 'After (PC)'), ('rg35xxsp', 'RG35XX SP')):
            v = c[k]
            if v: o += '- %s: %s. Faults: %s.\n' % (n, v['from'], '; '.join('%s (%d)' % (f[1], f[0]) for f in v['faults']) or 'none known')
            else: o += '- %s: %s\n' % (n, c.get(k + '_why', 'not run yet.'))
        o += '\n'
    o += '</details>\n'
    o += '\n## Original cores on the RG35XX SP\n\nWhere both ran on the handheld with the same benchmark. "Load" is all processor cores together, "at most" is the busiest one.\n\n'
    o += '| Core | Benchmark | Original | Ours |\n|---|---|---|---|\n' + ''.join('| %s | %s | %s | **%s** |\n' % tuple(x) for x in d['original_on_handheld'])
    o += '\nThe numbers are in [docs/scores.json](docs/scores.json), and [scripts/grade.py](scripts/grade.py) works out the points. State: %s.\n' % d['date']
    open(ROOT + '/SCORES.md', 'w').write(o)
    both = [c for c in C if c['before'] and not c['before'].get('handheld') and not grade(c['before'])[2] and not grade(c['after'])[2]]
    b, a = (sum(grade(c[k])[1] for c in both) / len(both) for k in ('before', 'after'))
    rg = [c for c in C if not c.get('usual') and c['rg35xxsp'] and not grade(c['rg35xxsp'])[2]]
    top = max(rg, key=lambda c: grade(c['rg35xxsp'])[1])
    s = ('**[Score](SCORES.md)** out of 100: the original core on a PC / with our changes on a PC / **with our changes on the RG35XX SP**.\n\n'
         'On a PC the average of %d cores went from %.0f to %.0f. The best one of these on the handheld is the %s core with %d. A usual core only has the score from the handheld. '
         '"–": no number yet, "+": at least, "ᴴ": the original was only measured on the handheld.'
         % (len(both), b, a, top['name'].split(',')[0], grade(top['rg35xxsp'])[1]))
    p = ROOT + '/README.md'; t = open(p).read(); A, Z = '<!-- scores -->', '<!-- /scores -->'
    if A in t: t = t[:t.index(A)] + A + '\n' + s + '\n' + t[t.index(Z):]
    else:
        m = '## Tested\n'; assert t.count(m) == 1
        t = t.replace(m, A + '\n' + s + '\n' + Z + '\n\n' + m)
    t = column(t, C); open(p, 'w').write(t)
    for c in C: page(c)
    print(s)

if __name__ == '__main__':
    main()
