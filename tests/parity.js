// Parity check: game-rule tables in app.js (web) vs godot/data.gd. Run: node tests/parity.js
// Plain text extraction (no Godot needed). Exits 1 on any mismatch.
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const root = path.join(__dirname, '..');
const web = fs.readFileSync(path.join(root, 'app.js'), 'utf8');
const gd = fs.readFileSync(path.join(root, 'godot', 'data.gd'), 'utf8');

// Return the source text of `const NAME = <value>` / `const NAME := <value>` (value only).
function extract(src, name) {
  const m = new RegExp('^const ' + name + '\\s*:?=\\s*', 'm').exec(src);
  if (!m) throw new Error('table not found: ' + name);
  let i = m.index + m[0].length;
  const start = i;
  if (!'[{'.includes(src[i])) { const e = src.indexOf('\n', i); return src.slice(start, e).replace(/;\s*$/, ''); }
  let depth = 0, q = null;
  for (; i < src.length; i++) {
    const c = src[i];
    if (q) { if (c === '\\') i++; else if (c === q) q = null; continue; }
    if (c === '"' || c === "'" || c === '`') q = c;
    else if (c === '[' || c === '{') depth++;
    else if (c === ']' || c === '}') { if (--depth === 0) return src.slice(start, i + 1); }
  }
  throw new Error('unbalanced table: ' + name);
}
// These GDScript literals are valid JS expressions once comments are dropped.
const load = (src, name) => vm.runInNewContext('(' + extract(src, name).replace(/^\s*#.*$/gm, '') + ')');

// Web reward is an inline ternary chain in newCase(); pull it out as {rarity: amount}.
function webRewards() {
  const m = /reward:\s*((?:pet\.rarity === '\w+' \? \d+ : )+\d+)/.exec(web);
  if (!m) throw new Error('web reward expression not found in app.js');
  const out = {};
  for (const [, r, n] of m[1].matchAll(/'(\w+)' \? (\d+)/g)) out[r] = +n;
  out.Common = +/: (\d+)$/.exec(m[1])[1]; // fallthrough value is the Common reward
  return out;
}

const tables = ['LOCATIONS', 'PET_BLUEPRINTS', 'AGENCY_LEVELS', 'PERSONALITY_AFFINITY', 'PATH_LENGTH',
  'PATH_ON_PERSONALITY_STOPS', 'BASE_SEARCHES_PER_DAY', 'RARITY_RANK', 'REPUTATION_TIERS', 'OWNERS'];
const pairs = tables.map(n => [n, load(web, n), load(gd, n)]);
pairs.push(['RARITY_REWARD', webRewards(), load(gd, 'RARITY_REWARD')]);

const mismatches = [];
function diff(p, a, b) {
  if (a === b) return;
  if (a && b && typeof a === 'object' && typeof b === 'object' && Array.isArray(a) === Array.isArray(b)) {
    if (Array.isArray(a) && a.length !== b.length) mismatches.push(`${p}: length web=${a.length} godot=${b.length}`);
    for (const k of new Set([...Object.keys(a), ...Object.keys(b)])) {
      if (!(k in a)) mismatches.push(`${p}.${k}: missing in web (godot=${JSON.stringify(b[k])})`);
      else if (!(k in b)) mismatches.push(`${p}.${k}: missing in godot (web=${JSON.stringify(a[k])})`);
      else diff(`${p}.${k}`, a[k], b[k]);
    }
    return;
  }
  mismatches.push(`${p}: web=${JSON.stringify(a)} godot=${JSON.stringify(b)}`);
}
for (const [n, a, b] of pairs) {
  const before = mismatches.length;
  diff(n, a, b);
  console.log(mismatches.length > before ? 'DIFF' : 'ok  ', n);
}
if (mismatches.length) {
  console.log('\nMISMATCHES (' + mismatches.length + '):');
  mismatches.forEach(m => console.log('  - ' + m));
  process.exit(1);
}
console.log('\nAll ' + pairs.length + ' tables match.');
