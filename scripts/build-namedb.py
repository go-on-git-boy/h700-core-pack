# Builds the two lists the apps download: names/<TAG>.tsv (CRC32 -> catalogue name) and
# art/<TAG>.tsv (short title -> cartridge picture file on images.launchbox-app.com). No pictures.
# python3 -I build-db.py <libretro-database> <LaunchBox Metadata.zip> <out>
import sys, re, os, zipfile, unicodedata, collections, xml.etree.ElementTree as ET
DB, META, OUT = sys.argv[1:4]
# tag: (catalogue files, LaunchBox platforms)
T = {'GB':(['Nintendo - Game Boy'],['Nintendo Game Boy','Nintendo Game Boy Color']),
 'GBC':(['Nintendo - Game Boy Color','Nintendo - Game Boy'],['Nintendo Game Boy Color','Nintendo Game Boy']),
 'GBA':(['Nintendo - Game Boy Advance'],['Nintendo Game Boy Advance']),
 'SFC':(['Nintendo - Super Nintendo Entertainment System'],['Super Nintendo Entertainment System']),
 'FC':(['Nintendo - Nintendo Entertainment System'],['Nintendo Entertainment System']),
 'N64':(['Nintendo - Nintendo 64'],['Nintendo 64']),
 'MD':(['Sega - Mega Drive - Genesis'],['Sega Genesis']), '32X':(['Sega - 32X'],['Sega 32X']),
 'SMS':(['Sega - Master System - Mark III'],['Sega Master System']), 'GG':(['Sega - Game Gear'],['Sega Game Gear']),
 'SG1000':(['Sega - SG-1000'],['Sega SG-1000']),
 'PCE':(['NEC - PC Engine - TurboGrafx 16'],['NEC TurboGrafx-16']),
 'SGFX':(['NEC - PC Engine SuperGrafx'],['PC Engine SuperGrafx']),
 'A2600':(['Atari - 2600'],['Atari 2600']), 'A5200':(['Atari - 5200'],['Atari 5200']), 'A7800':(['Atari - 7800'],['Atari 7800']),
 'LYNX':(['Atari - Lynx'],['Atari Lynx']), 'JAGUAR':(['Atari - Jaguar'],['Atari Jaguar']),
 'NGP':(['SNK - Neo Geo Pocket'],['SNK Neo Geo Pocket']), 'NGPC':(['SNK - Neo Geo Pocket Color'],['SNK Neo Geo Pocket Color']),
 'VB':(['Nintendo - Virtual Boy'],['Nintendo Virtual Boy']), 'PKM':(['Nintendo - Pokemon Mini'],['Nintendo Pokemon Mini']),
 'COLECO':(['Coleco - ColecoVision'],['ColecoVision']), 'INTV':(['Mattel - Intellivision'],['Mattel Intellivision']),
 'WS':(['Bandai - WonderSwan','Bandai - WonderSwan Color'],['WonderSwan','WonderSwan Color'])}
# disc consoles: picture of the disc itself, no checksum names
for t, plat in (('DC','Sega Dreamcast'), ('PS','Sony Playstation'), ('SEGACD','Sega CD'), ('SATURN','Sega Saturn'),
                ('PCECD','NEC TurboGrafx-CD'), ('3DO','3DO Interactive Multiplayer'), ('GC','Nintendo GameCube')):
    T[t] = ([], [plat])
T['NDS'] = (['Nintendo - Nintendo DS'], ['Nintendo DS'])
T['MGBA'] = T['GBA']; T['SGB'] = T['GB']; T['SUPA'] = T['SFC']

def norm(n):  # the same rule as norm_title() in photo.c
    # a middle dot or other sign between words still separates them
    n = ''.join(c if ord(c) < 128 or unicodedata.category(c)[0] in 'LMN' else ' ' for c in n)
    n = unicodedata.normalize('NFKD', n).encode('ascii','ignore').decode().lower()
    n = re.sub(r'\([^)]*\)|\[[^\]]*\]', '', n)
    n = re.sub(r'^(.*?), (the|a|an)\b', r'\2 \1', n.strip()).replace('&', ' and ')
    out, number = '', False
    for x in re.findall(r'[a-z0-9]+', n):
        if x in ('the','and','a','an'): continue
        is_number = bool(re.fullmatch(r'\d+|[ivx]+', x))
        if number and is_number: out += 'and'  # "I & II" is not "III"
        out += x; number = is_number
    return out

os.makedirs(OUT+'/names', exist_ok=True); os.makedirs(OUT+'/art', exist_ok=True)
for tag, (dats, _) in T.items():
    seen = {}
    for dat in dats:
        p = f'{DB}/metadat/no-intro/{dat}.dat'
        if not os.path.exists(p): print('missing', dat); continue
        for line in open(p, encoding='utf-8'):
            m = re.match(r'\s*rom \( name "(.+?)" size \d+ crc ([0-9A-Fa-f]{8})', line)
            if m: seen.setdefault(m[2].upper(), re.sub(r'\.\w{1,7}$', '', m[1]))
    if seen: open(f'{OUT}/names/{tag}.tsv', 'w').write(''.join(f'{c}\t{n}\n' for c, n in sorted(seen.items())))

# the scan of a real cartridge first; a fan's clean copy of the same label when there is no scan
KIND = {'Cart - Front': 0, 'Fanart - Cart - Front': 1, 'Disc': 0, 'Fanart - Disc': 1}
games = {}; alts = collections.defaultdict(list); imgs = collections.defaultdict(list)
with zipfile.ZipFile(META) as z, z.open('Metadata.xml') as f:
    it = ET.iterparse(f, events=('start','end')); _, root = next(it)
    for ev, e in it:
        if ev != 'end' or e.tag not in ('Game','GameAlternateName','GameImage'): continue
        g = lambda t: e.findtext(t) or ''
        if e.tag == 'Game': games[g('DatabaseID')] = (g('Platform'), g('Name'))
        elif e.tag == 'GameAlternateName': alts[g('DatabaseID')].append(g('AlternateName'))
        elif g('Type') in KIND: imgs[g('DatabaseID')].append((g('Type'), g('Region'), g('FileName')))
        e.clear(); root.clear()
rank = ['North America','United States','World','Europe']
place = lambda r: rank.index(r) if r in rank else 9
# A game's own title beats another game's alternate title, even when the game has no picture:
# a different game's cartridge is worse than none (Game Boy Gallery 2 is not Game & Watch Gallery 2).
own = collections.defaultdict(set)
for i, (p, n) in games.items(): own[p].add(norm(n))
for tag, (_, plats) in T.items():
    titles = set().union(*(own[p] for p in plats))
    best, japan = {}, {}  # japan: the Japanese cartridge, kept beside the other one
    for i, (p, n) in games.items():
        if p not in plats or i not in imgs: continue
        disc = tag in ('DC', 'PS', 'SEGACD', 'SATURN', 'PCECD', '3DO', 'GC')
        fits = [x for x in imgs[i] if ('Disc' in x[0]) == disc]
        if not fits: continue
        kind, region, f = min(fits, key=lambda x: (x[1] == 'Japan', KIND[x[0]], place(x[1])))
        for k, alt in [(norm(n), 0)] + [(norm(a), 1) for a in alts.get(i, [])]:
            if not k or (alt and k in titles): continue
            score = (alt, region == 'Japan', KIND[kind], place(region), plats.index(p))
            if region == 'Japan': f2 = 'J:' + f  # the app uses these for Japanese games only
            else: f2 = f
            if k not in best or score < best[k][0]: best[k] = (score, f2)
            jp = [x for x in fits if x[1] == 'Japan']
            if jp:
                jkind, _, jf = min(jp, key=lambda x: KIND[x[0]])
                jscore = (alt, KIND[jkind], plats.index(p))
                if k not in japan or jscore < japan[k][0]: japan[k] = (jscore, jf, i)
    def value(k, v):  # "picture", "J:japanese" or "picture|J:japanese"
        if k in japan and not v[1].startswith('J:') and japan[k][0][0] <= v[0][0]: return f'{v[1]}|J:{japan[k][1]}'
        return v[1]
    if best: open(f'{OUT}/art/{tag}.tsv', 'w').write(''.join(f'{k}\t{value(k, v)}\n' for k, v in sorted(best.items())))
