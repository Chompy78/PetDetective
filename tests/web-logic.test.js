// Headless logic test for the web app. Run: node tests/web-logic.test.js
const fs = require('fs');
const path = require('path');
const store = {};
global.localStorage = { getItem: k => store[k] ?? null, setItem: (k, v) => { store[k] = v; }, removeItem: k => { delete store[k]; } };
global.document = { getElementById: () => ({ set innerHTML(v) {} }), addEventListener() {}, body: {} };
global.window = { addEventListener() {} };
global.navigator = {};
global.confirm = () => true;
const legacy = { money: 500, day: 3, agencyLevel: 1, caseNumber: 4, rescued: [], records: [], photos: [], headlines: [], companions: [],
  activeCase: { id: 'x', name: 'Buddy', species: 'Labrador', icon: '🐕', rarity: 'Common', personality: 'Water Chaser', path: ['park', 'river', 'beach', 'river'], owner: { name: 'A', blurb: 'b' }, reward: 120, visited: [] },
  clues: [{ text: 'old clue', type: 'stale' }] };
store['pawsitive-detectives-save-v1'] = JSON.stringify(legacy);

let src = fs.readFileSync(path.join(__dirname, '..', 'app.js'), 'utf8').replace(/render\(\);?\s*$/m, '');
src += `
render = () => {};
const chk = (c, m) => { console.log(c ? 'ok  ' : 'FAIL', m); if (!c) process.exitCode = 1; };
const free = () => { lastActionTime = -1e9; };

// v1 -> v2 migration
chk(state.cases.length === 1 && state.cases[0].day === 3, 'v1 save migrated: case keeps its day');
chk(state.cases[0].clues.length === 1 && state.activeCase === undefined && state.day === undefined, 'v1 save migrated: clues moved, old fields gone');

// path generation for every personality, many runs
let bad = 0;
for (const bp of PET_BLUEPRINTS) for (let i = 0; i < 300; i++) {
  const p = generatePath(bp.personality);
  const fav = PERSONALITY_AFFINITY[bp.personality];
  if (p.length !== 4 || new Set(p).size !== 4 || p.filter(x => fav.includes(x)).length < 2 || p.some(x => !LOCATIONS.some(l => l.id === x))) bad++;
}
chk(bad === 0, 'paths: 4 distinct valid stops, >=2 on-personality, all 10 personalities x 300');
chk(PET_BLUEPRINTS.every(b => PERSONALITY_AFFINITY[b.personality]), 'every personality has affinities');

// multiple cases
state = createDefaultState();
newCase();
chk(state.cases.length === 1, 'first case');
newCase();
chk(state.cases.length === 1, 'second case refused at capacity 1');
state.agencyLevel = 1; newCase();
chk(state.cases.length === 2 && state.cases[0].name !== state.cases[1].name, 'second case allowed at level 1, different pet');
chk(state.selectedCase === 1, 'new case becomes selected');
state.money = 100; free(); nextDay();
chk(state.cases.every(c => c.day === 2), 'next day advances every case');
chk(state.money === 90, 'upkeep charged once, not per case');
selectCase(0);
const c0 = activeCase();
for (let i = 0; i < 4; i++) { free(); searchesUsedReset = 0; state.searchesUsed = 0; investigate(currentPetLocation(c0)); if (!state.cases.includes(c0)) break; }
chk(!state.cases.includes(c0) && state.cases.length === 1, 'solving removes only that case');
chk(state.selectedCase === 0 && activeCase() !== null, 'selection stays valid');
const c1 = activeCase(); const before = c1.clues.length; state.searchesUsed = 0;
free(); investigate(LOCATIONS.find(l => !c1.path.includes(l.id)).id);
chk(c1.clues.length === before + 1, 'clues go to the selected case');
dropCase();
chk(state.cases.length === 0 && activeCase() === null, 'drop case');
// searches shared across cases
state.agencyLevel = 1; newCase(); newCase(); state.searchesUsed = 0;
const a = state.cases[0], b = state.cases[1];
for (const c of [a, b]) { state.selectedCase = state.cases.indexOf(c); free(); investigate(LOCATIONS.find(l => !c.path.includes(l.id)).id); }
chk(state.searchesUsed === 2, 'search budget shared between cases');

// every view renders (as strings) with 0, 1 and 2 cases
state = createDefaultState();
const views = () => [headerHtml(), casePanelHtml(), mapHtml(), notebookHtml(), collectionHtml(), hqHtml(), agencyHtml(), tasksHtml(), mainHtml()];
chk(views().every(v => typeof v === 'string' && !v.includes('undefined')), 'views render with no case');
newCase(); chk(views().every(v => typeof v === 'string' && !v.includes('undefined')), 'views render with 1 case');
state.agencyLevel = 2; newCase(); chk(views().every(v => typeof v === 'string' && !v.includes('undefined')) && casePanelHtml().includes('case-switcher'), 'views render with 2 cases + switcher');
`;
eval(src);
