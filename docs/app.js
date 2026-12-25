import { CORES, GAMES, GROUP_PAGES, readAll, readTree } from './catalog.js';
import { ZipWriter } from './zip.js';

const $ = id => document.getElementById(id);
const raw = (repo, path) => `https://raw.githubusercontent.com/${repo}/main/${path.split('/').map(encodeURIComponent).join('/')}`;
const mb = n => n < 1e5 ? '0.1 MB' : n < 1e7 ? (n / 1e6).toFixed(1) + ' MB' : Math.round(n / 1e6) + ' MB';
const many = (n, word) => `${n} ${word}${n === 1 ? '' : 's'}`;

let list = null, busy = null, lastUrl = null;
const picked = new Set();
const all = () => list.groups.flatMap(g => g.items);

// ---- the lists

async function get(url, signal) {
  for (let turn = 0; ; turn++) {
    let r = null;
    try {
      r = await fetch(url, { signal });
      if (r.ok) return await r.arrayBuffer();
    } catch (e) { if (signal?.aborted) throw e; }
    const again = !r || r.ok || r.status === 429 || r.status >= 500;
    if (!again || turn === 4) throw new Error(r && !r.ok ? `GitHub answered ${r.status}` : 'the connection broke off');
    await new Promise(done => setTimeout(done, 1000 * 2 ** turn));
    signal?.throwIfAborted();
  }
}

async function load() {
  const text = async (repo, path) => {
    const r = await fetch(raw(repo, path));
    if (!r.ok) throw new Error('no list');
    return r.text();
  };
  const tree = async repo => {
    const r = await fetch(`https://api.github.com/repos/${repo}/git/trees/main?recursive=1`);
    if (!r.ok) throw new Error('no file list');
    return readTree(await r.json());
  };
  try {
    list = readAll(...await Promise.all([text(CORES, 'README.md'), tree(CORES), Promise.all(GROUP_PAGES.map(g => text(GAMES, g + '/README.md'))), tree(GAMES)]));
    $('message').textContent = '';
  } catch {
    // GitHub limits how often its file list can be asked for: use the copy beside this page
    const r = await fetch('list.json');
    if (!r.ok) throw new Error('no copy');
    list = await r.json();
    $('message').textContent = `GitHub's current list can't be reached right now. This is the list of ${list.date}; newer files may be missing.`;
  }
}

// ---- the page

function el(tag, props = {}, ...children) {
  const e = Object.assign(document.createElement(tag), props);
  e.append(...children);
  return e;
}

function show() {
  let kind = '';
  for (const group of list.groups) {
    if (group.kind !== kind) {
      kind = group.kind;
      $('groups').append(el('h2', { textContent: kind === 'core' ? 'Cores' : 'PurMark Emulation Benchmarks' }));
    }
    const box = el('input', { type: 'checkbox', ariaLabel: `All: ${group.name}` });
    const count = el('span', { className: 'count' });
    const open = el('button', { type: 'button' }, el('span', { textContent: group.name }), count);
    const ul = el('ul', { hidden: true });
    open.ariaExpanded = 'false';
    open.onclick = () => { group.open = !group.open; update(); };
    // While searching, "all" means all that are shown
    box.onchange = () => {
      for (const i of group.items) if (!i.li.hidden) box.checked ? picked.add(i.id) : picked.delete(i.id);
      update();
    };
    for (const i of group.items) {
      i.box = el('input', { type: 'checkbox' });
      i.box.onchange = () => { i.box.checked ? picked.add(i.id) : picked.delete(i.id); update(); };
      const name = el('span', { className: 'name' }, i.name, el('small', { textContent: i.detail }));
      if (i.noSale) name.append(el('small', { className: 'nosale', textContent: 'No commercial use' }));
      i.li = el('li', {},
        el('label', {}, i.box, name, el('span', { className: 'size', textContent: mb(i.size) })),
        el('a', { href: i.page, target: '_blank', rel: 'noopener', textContent: 'Page', ariaLabel: `Page of ${i.name}, ${i.detail}` }));
      ul.append(i.li);
    }
    Object.assign(group, { box, count, button: open, ul });
    group.section = el('section', {}, el('div', { className: 'head' }, el('label', {}, box), open), ul);
    $('groups').append(group.section);
  }
  if (list.build.length) {
    $('build').append('Not here, because a finished core would contain programs or data of others. You can build them yourself: ');
    list.build.forEach((b, n) => $('build').append(n ? ', ' : '', el('a', { href: b.page, textContent: b.system })));
    $('build').append('.');
    $('build').hidden = false;
  }
}

function update() {
  const words = $('search').value.toLowerCase().split(/\s+/).filter(Boolean);
  let found = 0;
  for (const g of list.groups) {
    let shown = 0, on = 0, total = 0;
    for (const i of g.items) {
      const text = `${i.name} ${i.detail} ${i.id}`.toLowerCase();
      const hit = words.every(w => text.includes(w));
      i.li.hidden = !hit;
      i.box.checked = picked.has(i.id);
      i.box.disabled = !!busy;
      if (picked.has(i.id)) total++;
      if (hit) { shown++; if (picked.has(i.id)) on++; }
    }
    found += shown;
    g.section.hidden = !shown;
    g.box.checked = shown > 0 && on === shown;
    g.box.indeterminate = on > 0 && on < shown;
    g.box.disabled = !!busy;
    g.count.textContent = total ? `${total} of ${g.items.length}` : `${g.items.length}`;
    const open = words.length > 0 || !!g.open;
    g.ul.hidden = !open;
    g.button.ariaExpanded = String(open);
  }
  for (const h of document.querySelectorAll('h2')) {
    let s = h.nextElementSibling, any = false;
    for (; s && s.tagName === 'SECTION'; s = s.nextElementSibling) any ||= !s.hidden;
    h.hidden = !any;
  }
  if (words.length) $('message').textContent = found ? '' : 'Nothing found.';
  else if ($('message').textContent === 'Nothing found.') $('message').textContent = '';
  if (busy) return;
  const items = all().filter(i => picked.has(i.id));
  const cores = items.filter(i => i.kind === 'core').length, games = items.length - cores;
  $('summary').textContent = items.length
    ? [cores && many(cores, 'core'), games && many(games, 'benchmark')].filter(Boolean).join(', ') +
      `, ${mb(items.reduce((n, i) => n + i.size, 0))} to load`
    : 'Nothing picked yet';
  $('go').disabled = !items.length;
  $('go').textContent = 'Get ZIP';
  $('clear').hidden = !items.length;
  $('clear').textContent = 'Clear';
}

// ---- the ZIP

function about(items) {
  const cores = items.filter(i => i.kind === 'core'), games = items.filter(i => i.kind === 'game');
  const lines = ['Put together with the ZIP builder on ' + new Date().toISOString().slice(0, 10), ''];
  if (cores.length) {
    lines.push('CORES (folder "cores")',
      'For handhelds with the Allwinner H700 chip. Each folder has the core (.so), its info file, how to install it, and its licenses.',
      'No BIOS files are included. The page of a core says if it needs one, and has the source and our changes.', '');
    for (const c of cores) lines.push(`- ${c.name}: ${c.detail}${c.noSale ? '. NO COMMERCIAL USE' : ''}`, `  ${c.page}`);
    lines.push('');
  }
  if (games.length) {
    lines.push('PURMARK EMULATION BENCHMARKS (folder "benchmarks")',
      'Copy a game to the folder of its system and start it. Don\'t press anything, and wait for the results.',
      'If a game is a .zip, read its page first: some emulators need it unpacked, others need the .zip as it is.',
      'They are free and not for sale, see LICENSE.txt and BUNDLING.txt there.', '');
    for (const g of games) lines.push(`- ${g.name}: benchmarks/${g.id}`, `  ${g.page}`);
  }
  return lines.join('\r\n') + '\r\n';
}

async function make() {
  const items = all().filter(i => picked.has(i.id));
  const jobs = new Map(); // one job per file, also if two games share it
  const job = (repo, path, to) => jobs.set(repo + path, { repo, path, to });
  for (const i of items) for (const p of i.paths) {
    if (i.kind === 'game') job(GAMES, p, (z, b) => z.add('benchmarks/' + p, b));
    else if (p.endsWith('.zip')) job(CORES, p, (z, b) => z.addZip('cores/', b));
    else job(CORES, p, (z, b) => z.add('cores/' + p.split('/').pop(), b));
  }
  if (items.some(i => i.kind === 'game')) {
    job(GAMES, 'LICENSE', (z, b) => z.add('benchmarks/LICENSE.txt', b));
    job(GAMES, 'BUNDLING.md', (z, b) => z.add('benchmarks/BUNDLING.txt', b));
  }
  busy = new AbortController();
  update();
  $('progress').hidden = false;
  $('go').disabled = true;
  $('clear').hidden = false;
  $('clear').textContent = 'Stop';
  const queue = [...jobs.values()], total = queue.length, zip = new ZipWriter();
  let done = 0;
  const step = () => {
    $('summary').textContent = `Loading file ${Math.min(done + 1, total)} of ${total}`;
    $('progress').firstElementChild.style.width = 100 * done / total + '%';
  };
  step();
  let problem = '';
  try {
    await zip.add('READ ME.txt', new TextEncoder().encode(about(items)));
    const worker = async () => {
      for (let j; (j = queue.shift());) {
        try {
          const bytes = new Uint8Array(await get(raw(j.repo, j.path), busy.signal));
          await j.to(zip, bytes);
        } catch (e) {
          if (!busy.signal.aborted) problem ||= `No ZIP was made: ${j.path.split('/').pop()} couldn't be added (${e.message}). Try again.`;
          busy.abort();
          throw e;
        }
        done++;
        step();
      }
    };
    await Promise.all(Array.from({ length: 4 }, worker));
    const blob = zip.finish();
    if (lastUrl) URL.revokeObjectURL(lastUrl);
    lastUrl = URL.createObjectURL(blob);
    const a = el('a', { href: lastUrl, download: `h700-pack-${new Date().toISOString().slice(0, 10)}.zip`, textContent: 'Save again' });
    document.body.append(a); a.click(); a.remove();
    busy = null;
    update();
    $('summary').replaceChildren(`Your ZIP is ready, ${mb(blob.size)}. `, a);
  } catch (e) {
    const stopped = !problem && busy?.signal.aborted;
    busy = null;
    update();
    if (!stopped) $('summary').textContent = problem || `No ZIP was made: ${e.message}.`;
  }
  $('progress').hidden = true;
}

$('search').oninput = () => list && update();
$('go').onclick = make;
$('clear').onclick = () => { if (busy) busy.abort(); else { picked.clear(); update(); } };

load().then(() => { show(); update(); }, () => {
  $('message').textContent = 'The lists can\'t be loaded right now. Please try again later.';
});
