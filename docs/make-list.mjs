// Writes list.json, the copy that the page uses when GitHub's file list can't be reached.
// node docs/make-list.mjs <folder of h700-core-pack> <folder of emulator-benchmark-roms>
import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { GROUP_PAGES, readAll } from './catalog.js';

const [cores, games] = process.argv.slice(2);
const files = dir => new Map(execFileSync('git', ['-C', dir, 'ls-tree', '-rlz', 'HEAD'], { encoding: 'utf8', maxBuffer: 1 << 28 })
  .split('\0').filter(Boolean).map(l => { const [meta, path] = l.split('\t'); return [path, Number(meta.trim().split(/\s+/)[3])]; }));
const page = file => readFileSync(file, 'utf8');
const list = readAll(page(`${cores}/README.md`), files(cores), GROUP_PAGES.map(g => page(`${games}/${g}/README.md`)), files(games));
const date = new Date().toISOString().slice(0, 10);
writeFileSync(new URL('list.json', import.meta.url), JSON.stringify({ date, ...list }, null, 1) + '\n');
for (const g of list.groups) console.log(`${g.items.length} ${g.name}`);
console.log(`${list.build.length} to build yourself`);
