// E2E flows for the web build. Usage: NODE_PATH=<playwright-core dir> node flows.cjs [fr|en|all] [size|all] [flowName]
// Each flow runs in a fresh browser context (empty local storage). Screenshots: ../screens/<screen>_<size>_<locale>.png
const L = require('./lib.cjs');
const T = {
  fr: { offline: 'Jouer hors ligne', newSession: 'Nouvelle session', account: 'Compte', settings: 'Réglages', addLabel: 'Ajouter un joueur', add: 'Ajouter',
    next: (n) => `Suivant (${n})`, start: 'Commencer', rematch: 'Revanche', other: 'Autre jeu', endSession: 'Terminer la session', end: 'Terminer', keep: 'Continuer',
    play: 'Jouer', history: 'Historique', stats: 'Stats', statsTitle: 'Statistiques', light: 'Clair', games: 'Jeux affichés', players: 'Joueurs', wins: 'Alice gagne !',
    remove: 'Retirer (1)', archived: /^Archivés \(1\)/, restore: 'Restaurer', straight: 'Straight-out', other_lang: 'English', otherSettings: 'Settings', signIn: 'Se connecter',
    gameStep: 'Jeu', back: 'Retour', backMenu: 'Retour au menu' },
  en: { offline: 'Play offline', newSession: 'New session', account: 'Account', settings: 'Settings', addLabel: 'Add a player', add: 'Add',
    next: (n) => `Next (${n})`, start: 'Start', rematch: 'Rematch', other: 'Another game', endSession: 'End the session', end: 'End', keep: 'Keep playing',
    play: 'Play', history: 'History', stats: 'Stats', statsTitle: 'Statistics', light: 'Light', games: 'Games shown', players: 'Players', wins: 'Alice wins!',
    remove: 'Remove (1)', archived: /^Archived \(1\)/, restore: 'Restore', straight: 'Straight-out', other_lang: 'Français', otherSettings: 'Réglages', signIn: 'Sign in',
    gameStep: 'Game', back: 'Back', backMenu: 'Back to menu' },
};

async function startOffline(p, t) { await L.click(p, t.offline); await L.expect(p, t.newSession, 'home'); }
async function newGame(p, t, loc, size, shots) {
  await L.click(p, t.newSession);
  await L.type(p, t.addLabel, 'Alice'); await L.click(p, t.add); await L.expect(p, t.next(1), 'Alice added');
  await L.type(p, t.addLabel, 'Bob'); await L.click(p, t.add); await L.expect(p, t.next(2), 'Bob added');
  if (shots) await L.shot(p, 'setup1', size, loc);
  await L.click(p, t.next(2));
  if (shots) await L.shot(p, 'setup2', size, loc);
  await L.click(p, 'X01');
  await L.click(p, '301'); await L.click(p, t.straight);
  if (shots) await L.shot(p, 'setup3', size, loc);
  await L.click(p, t.start);
}
// Alice 180 (quick), Bob 1, Alice 100, Bob 1, Alice 21 => finish (straight-out). Dialog asks darts used.
async function playToEnd(p, t, loc, size, shots) {
  await L.click(p, '180'); await L.click(p, '1'); await L.click(p, 'OK');
  if (shots) await L.shot(p, 'game', size, loc);
  await L.click(p, '100'); await L.click(p, '1'); await L.click(p, 'OK');
  await L.click(p, '2'); await L.click(p, '1'); await L.click(p, 'OK');
  await L.click(p, '3');
  await L.expect(p, t.wins, 'win banner');
  if (shots) await L.shot(p, 'result', size, loc);
}
async function playedSession(p, t, loc, size) {
  await startOffline(p, t); await newGame(p, t, loc, size, false); await playToEnd(p, t, loc, size, false);
  await L.click(p, t.endSession); await L.click(p, t.end); await L.expect(p, t.newSession, 'home after end');
}
const nav = (p, tab) => L.click(p, tab);

const flows = {
  async welcome(p, t, loc, size) {
    await L.expect(p, t.offline, 'welcome offline button'); await L.shot(p, 'welcome', size, loc);
    await startOffline(p, t); await L.shot(p, 'home', size, loc);
  },
  async account(p, t, loc, size) {
    await startOffline(p, t); await L.click(p, t.account); await L.shot(p, 'accountmenu', size, loc);
    await L.click(p, t.signIn); await L.expect(p, 'Email', 'account form'); await L.shot(p, 'account', size, loc);
  },
  async x01Rematch(p, t, loc, size) {
    await startOffline(p, t); await newGame(p, t, loc, size, true); await playToEnd(p, t, loc, size, true);
    await L.click(p, t.rematch); await L.expect(p, '301', 'rematch game'); await L.expect(p, t.straight, 'rematch rules kept');
  },
  async otherGame(p, t, loc, size) {
    await startOffline(p, t); await newGame(p, t, loc, size, false); await playToEnd(p, t, loc, size, false);
    await L.click(p, t.other); await L.expect(p, 'Cricket', 'game picker'); await L.shot(p, 'gamepicker', size, loc);
  },
  async historyStats(p, t, loc, size) {
    await playedSession(p, t, loc, size);
    await L.shot(p, 'home_after', size, loc);
    await nav(p, t.history); await L.expect(p, 'Alice, Bob', 'history row'); await L.shot(p, 'history', size, loc);
    await L.clickRe(p, /Alice, Bob/); await L.expect(p, loc === 'fr' ? '100,3' : '100.3', 'detail avg');
    await L.shot(p, 'detail', size, loc);
    await L.click(p, t.back); await L.expect(p, 'Alice, Bob', 'back to history list');
    await nav(p, t.stats); await L.expect(p, t.statsTitle, 'stats'); await L.shot(p, 'stats', size, loc);
  },
  async settings(p, t, loc, size) {
    await playedSession(p, t, loc, size);
    await L.click(p, t.account); await L.click(p, t.settings); await L.shot(p, 'settings', size, loc);
    // players: remove Bob -> archived -> restore
    await L.click(p, t.players); await L.click(p, 'Bob'); await L.shot(p, 'players', size, loc);
    await L.clickRe(p, /^(Retirer|Remove) \(1\)/); await L.shot(p, 'players_remove', size, loc);
    // dialog confirm button has the same label as the bar button; click the last one
    const btns = L.host(p).getByRole('button', { name: /^(Retirer|Remove) \(1\)/ }); await btns.last().click({ force: true }); await p.waitForTimeout(700);
    await L.clickRe(p, t.archived); await L.expect(p, t.restore, 'archived section');
    await L.shot(p, 'players_archived', size, loc);
    await L.click(p, t.restore); await p.waitForTimeout(500);
    if (await L.has(p, t.restore)) throw new Error('player still archived after restore');
    await L.click(p, t.back);
    // games shown: untick Golf (done after players: Joueurs row scrolls out of the semantics tree once the list is scrolled)
    await L.clickRe(p, new RegExp('^' + t.games)); await L.expect(p, 'Golf', 'games list'); await L.shot(p, 'games', size, loc);
    await L.click(p, 'Golf'); await L.click(p, t.back);
    // theme light
    await L.click(p, t.light); await p.waitForTimeout(500); await L.shot(p, 'settings_light', size, loc);
    // language override
    await L.click(p, t.other_lang); await L.expect(p, t.otherSettings, 'language switched'); await L.shot(p, 'settings_otherlang', size, loc);
  },
  async navBack(p, t, loc, size) {
    await playedSession(p, t, loc, size);
    for (const tab of [t.history, t.stats, t.play]) { await nav(p, tab); }
    await L.click(p, t.newSession); await L.click(p, t.back); await L.expect(p, t.newSession, 'back arrow from setup');
    await L.click(p, t.newSession); await p.goBack(); await p.waitForTimeout(800);
    if (!p.url().startsWith('http://localhost')) throw new Error('browser back left the app: ' + p.url());
    if (!(await L.has(p, t.newSession)) && !(await L.has(p, t.offline))) throw new Error('browser back from setup: unexpected screen\n' + (await L.tree(p)).slice(0, 400));
    await L.click(p, t.account); await L.click(p, t.settings); await p.goBack(); await p.waitForTimeout(800);
    if (!p.url().startsWith('http://localhost')) throw new Error('browser back from settings left the app');
    if (!(await L.has(p, t.newSession))) throw new Error('browser back from settings did not return home\n' + (await L.tree(p)).slice(0, 400));
  },
};

(async () => {
  const [locArg = 'all', sizeArg = 'all', only] = process.argv.slice(2);
  const locs = locArg === 'all' ? ['fr', 'en'] : [locArg];
  const sizes = sizeArg === 'all' ? Object.keys(L.SIZES) : [sizeArg];
  const browser = await L.chromium.launch({ channel: 'chrome' });
  let failed = 0;
  for (const loc of locs) for (const size of sizes) for (const [name, fn] of Object.entries(flows).filter(([n]) => !only || n === only)) {
    const { ctx, page, logs } = await L.open(browser, loc, size);
    let res = 'PASS', err = '';
    try { await fn(page, T[loc], loc, size); } catch (e) { res = 'FAIL'; err = e.message.split('\n').slice(0, 6).join(' | '); failed++; try { await L.shot(page, 'FAIL_' + name, size, loc); } catch (_) {} }
    console.log(`${res} ${loc} ${size} ${name}${err ? ' :: ' + err : ''}`);
    for (const l of [...new Set(logs)]) console.log(`   LOG ${loc} ${size} ${name}: ${l}`);
    await ctx.close();
  }
  await browser.close();
  process.exit(failed ? 1 : 0);
})();
