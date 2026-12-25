// Reads the lists from the main page of the cores and from the group pages of the
// benchmark games, so that a new upload shows up here without any change to this page.

export const CORES = 'go-on-git-boy/h700-core-pack';
export const GAMES = 'go-on-git-boy/PurMark-Emulation-Benchmarks';

const plain = s => s
  .replace(/<br>/g, ' ')
  .replace(/!?\[([^\]]*)\]\([^)]*\)/g, '$1')
  .replace(/\*\*|<[^>]*>|`/g, '')
  .replace(/\s+/g, ' ').trim();

const cells = line => line.replace(/^\|\s*|\s*\|\s*$/g, '').split(/\s\|\s/);
const download = (line, repo) => {
  const m = line.match(/\[download\]\((\S+)\)/);
  const start = `https://github.com/${repo}/raw/main/`;
  return m && m[1].startsWith(start) ? decodeURIComponent(m[1].slice(start.length)) : null;
};

// files: Map of path -> size, everything in the repository
export function readCores(readme, files) {
  const groups = [], build = [];
  let heading = '', group = null;
  for (const line of readme.split('\n')) {
    const h = line.match(/^##+ (.*)/);
    if (h) { heading = h[1].trim(); group = null; continue; }
    const m = line.match(/^\| (\*\*.+?)<br>\[([^\]]+)\]\((cores\/[^)/]+)\/README\.md\)/);
    if (!m) continue;
    const system = plain(m[1]), core = m[2], page = `https://github.com/${CORES}/tree/main/${m[3]}`;
    const path = download(line, CORES);
    if (!path) { build.push({ system, core, page }); continue; }
    if (!files.has(path)) continue;
    // A license can ask that the source lies beside the core
    const stem = path.replace(/\.zip$/, '');
    const paths = [path, ...[...files.keys()].filter(p => p.startsWith(stem + '-source.'))];
    if (!group) groups.push(group = { kind: 'core', name: heading, items: [] });
    group.items.push(item({
      id: path, kind: 'core', name: system, detail: core, page, paths,
      noSale: /no commercial use/i.test(line),
    }, files));
  }
  return { groups, build };
}

// Each group of games has its own page. This puts them behind each other, with the name of the group as a heading.
export const GROUP_PAGES = ['consoles', 'handhelds', 'computers', 'arcade', 'engines'];
export const joinPages = pages => pages.map(p => p.replace(/^## /gm, '### ').replace(/^# /m, '## ')).join('\n');

export function readGames(readme, files) {
  const groups = [];
  let heading = '', group = null;
  const rows = [];
  for (const line of readme.split('\n')) {
    const h = line.match(/^## (.*)/);
    if (h) { heading = h[1].trim(); group = null; continue; }
    const path = line.startsWith('| [<img') && download(line, GAMES);
    if (!path) continue;
    if (!files.has(path)) continue;
    if (!group) groups.push(group = { kind: 'game', name: heading, items: [] });
    rows.push({ line, path, group });
  }
  const main = new Set(rows.map(r => r.path));
  const byFolder = new Map();
  for (const p of files.keys()) {
    const f = p.slice(0, p.lastIndexOf('/'));
    if (!byFolder.has(f)) byFolder.set(f, []);
    byFolder.get(f).push(p);
  }
  for (const { line, path, group } of rows) {
    const c = cells(line), folder = path.slice(0, path.lastIndexOf('/'));
    // Licenses, start scripts and the page come along; pictures, source and other games don't
    const beside = byFolder.get(folder).filter(p =>
      p !== path && !main.has(p) && !/\/(preview|pictures[^/]*)\.png$/.test(p));
    group.items.push(item({
      id: path, kind: 'game', name: plain(c[1].match(/^\*\*(.+?)\*\*/)[1]),
      detail: 'Tested on ' + plain(c[1].match(/<br>Tested on: (.+)$/)[1]),
      page: `https://github.com/${GAMES}/tree/main/${folder}`,
      paths: [path, ...beside], noSale: false,
    }, files));
  }
  return { groups };
}

const item = (o, files) => ({ ...o, size: o.paths.reduce((n, p) => n + files.get(p), 0) });

export function readTree(json) {
  if (json.truncated || !Array.isArray(json.tree)) throw new Error('incomplete file list');
  return new Map(json.tree.filter(e => e.type === 'blob').map(e => [e.path, e.size]));
}

export function readAll(coreReadme, coreFiles, gamePages, gameFiles) {
  const c = readCores(coreReadme, coreFiles), g = readGames(joinPages(gamePages), gameFiles);
  if (!c.groups.length || g.groups.length !== GROUP_PAGES.length) throw new Error('the lists have a new form');
  return { groups: [...c.groups, ...g.groups], build: c.build };
}
