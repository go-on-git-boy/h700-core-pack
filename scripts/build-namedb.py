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
T['MGBA'] = T['GBA']; T['SGB'] = T['GB']; T['SUPA'] = T['SFC']

def norm(n):  # the same rule as norm_title() in photo.c
    n = unicodedata.normalize('NFKD', n).encode('ascii','ignore').decode().lower()
    n = re.sub(r'\([^)]*\)|\[[^\]]*\]', '', n)
    n = re.sub(r'^(.*?), (the|a|an)\b', r'\2 \1', n.strip()).replace('&', ' and ')
    return ''.join(w for w in re.findall(r'[a-z0-9]+', n) if w not in ('the','and','a','an'))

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

games = {}; alts = collections.defaultdict(list); imgs = collections.defaultdict(list)
with zipfile.ZipFile(META) as z, z.open('Metadata.xml') as f:
    it = ET.iterparse(f, events=('start','end')); _, root = next(it)
    for ev, e in it:
        if ev != 'end' or e.tag not in ('Game','GameAlternateName','GameImage'): continue
        g = lambda t: e.findtext(t) or ''
        if e.tag == 'Game': games[g('DatabaseID')] = (g('Platform'), g('Name'))
        elif e.tag == 'GameAlternateName': alts[g('DatabaseID')].append(g('AlternateName'))
        elif g('Type') == 'Cart - Front': imgs[g('DatabaseID')].append((g('Region'), g('FileName')))
        e.clear(); root.clear()
rank = ['North America','United States','World','Europe']
idx = collections.defaultdict(dict)
for i, (p, n) in games.items():
    if i not in imgs: continue
    best = min(imgs[i], key=lambda x: rank.index(x[0]) if x[0] in rank else 9)[1]
    idx[p].setdefault(norm(n), best)
    for a in alts.get(i, []):
        if norm(a): idx[p].setdefault(norm(a), best)
for tag, (_, plats) in T.items():
    seen = {}
    for p in plats:
        for k, v in idx.get(p, {}).items():
            if k: seen.setdefault(k, v)
    if seen: open(f'{OUT}/art/{tag}.tsv', 'w').write(''.join(f'{k}\t{v}\n' for k, v in sorted(seen.items())))
