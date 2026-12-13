const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const assert = require('node:assert/strict');
// Local-only audit: replaces fixtures and rules in this isolated demo namespace.
// Requires Auth on 9197 and Realtime Database on 9017; never targets Firebase production.
const project = 'demo-stickr-security-audit';
const namespace = project + '-default-rtdb';
const base = 'http://127.0.0.1:9017';
const results = [];
async function request(method, location, value, token) {
  const url = new URL(`${base}/${location}.json`);
  assert.equal(url.hostname, '127.0.0.1');
  url.searchParams.set('ns', namespace);
  if (token && token !== 'owner') url.searchParams.set('auth', token);
  const response = await fetch(url, {
    method, signal: AbortSignal.timeout(10000),
    headers: token === 'owner' ? {Authorization: 'Bearer owner'} : {},
    ...(value !== undefined ? {body: JSON.stringify(value)} : {}),
  });
  return {status: response.status, value: await response.json()};
}
async function account(name, anonymous = false) {
  const response = await fetch('http://127.0.0.1:9197/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake', {
    method: 'POST', signal: AbortSignal.timeout(10000), headers: {'Content-Type': 'application/json'},
    body: JSON.stringify(anonymous ? {returnSecureToken: true} : {email: `${name}-${Date.now()}@example.test`, password: 'Audit-only-password-941', returnSecureToken: true}),
  });
  const value = await response.json();
  assert.equal(response.status, 200, 'Auth emulator signup must succeed');
  assert.equal(JSON.parse(Buffer.from(value.idToken.split('.')[1], 'base64url')).aud, project);
  return {uid: value.localId, token: value.idToken};
}
async function main() {
  const a = await account('alice');
  const b = await account('bob');
  const A = `users/${a.uid}`;
  const B = `users/${b.uid}`;
  const fixture = {users: {
    [a.uid]: {username: 'Alice', albums: {wc2026: {'1': true, '2': false}, paniniwc2026: {'00': true, FWC1: false}}, cards: {'1': true}},
    [b.uid]: {username: 'Bob', albums: {wc2026: {'1': false}}},
  }};
  // expected is the secure outcome. The baseline is intentionally measured,
  // not treated as secure merely because an invalid own-account write succeeds.
  const cases = [
    ['anonymous read user', 'isolation', 'GET', A, undefined, null, false],
    ['anonymous read sticker', 'isolation', 'GET', `${A}/albums/wc2026/1`, undefined, null, false],
    ['anonymous write profile', 'isolation', 'PUT', `${A}/username`, 'Mallory', null, false],
    ['anonymous delete user', 'isolation', 'DELETE', A, undefined, null, false],
    ['owner reads own profile', 'normal', 'GET', A, undefined, a.token, true],
    ['owner reads own stickers', 'normal', 'GET', `${A}/albums/wc2026`, undefined, a.token, true],
    ['owner cannot read other user', 'isolation', 'GET', B, undefined, a.token, false],
    ['other user cannot read owner', 'isolation', 'GET', A, undefined, b.token, false],
    ['owner cannot write other username', 'isolation', 'PUT', `${B}/username`, 'Mallory', a.token, false],
    ['owner cannot write other sticker', 'isolation', 'PUT', `${B}/albums/wc2026/1`, true, a.token, false],
    ['owner cannot delete other user', 'isolation', 'DELETE', B, undefined, a.token, false],
    ['owner cannot list all users', 'isolation', 'GET', 'users', undefined, a.token, false],
    ['owner cannot read database root', 'isolation', 'GET', '', undefined, a.token, false],
    ['owner cannot replace users root', 'isolation', 'PUT', 'users', { [a.uid]: {username: 'Alice'} }, a.token, false],
    ['mixed-owner root update is denied atomically', 'isolation', 'PATCH', '', {[`${A}/username`]: 'Alicia', [`${B}/username`]: 'Mallory'}, a.token, false],
    ['unrelated root path is denied', 'isolation', 'PUT', 'admin', true, a.token, false],
    ['valid username update', 'normal', 'PUT', `${A}/username`, 'Alicia', a.token, true],
    ['existing long username stays supported', 'normal', 'PUT', `${A}/username`, 'a'.repeat(40), a.token, true],
    ['username at 64-character maximum is allowed', 'normal', 'PUT', `${A}/username`, 'a'.repeat(64), a.token, true],
    ['Unicode username at maximum is allowed', 'normal', 'PUT', `${A}/username`, '\u010d'.repeat(64), a.token, true],
    ['username containing only t stays supported', 'normal', 'PUT', `${A}/username`, 'ttt', a.token, true],
    ['Unicode username stays supported', 'normal', 'PUT', `${A}/username`, '\u010d\u0107\u0161', a.token, true],
    ['username with interior spaces is allowed', 'normal', 'PUT', `${A}/username`, 'A Č Š', a.token, true],
    ['username with emoji is allowed', 'normal', 'PUT', `${A}/username`, 'A⚽😀', a.token, true],
    ...['A\u2028B', 'A\u2029B'].map(name =>
      [`reject line separator ${JSON.stringify(name)}`, 'validation', 'PUT', `${A}/username`, name, a.token, false]),
    ...[' Alice', 'Alice ', '\u00a0Alice', 'Alice\u00a0', '\u2003Alice', 'Alice\u2003', '\ufeffAlice', 'Alice\ufeff', '\u3000\u3000\u3000', 'A\tB', 'A\nB', 'A\rB', 'A\x00B', 'A\x1fB', 'A\x7fB', 'A\x85B', 'A\x9fB'].map(name =>
      [`reject noncanonical/control username ${JSON.stringify(name)}`, 'validation', 'PUT', `${A}/username`, name, a.token, false]),
    ['collected true is allowed', 'normal', 'PUT', `${A}/albums/wc2026/2`, true, a.token, true],
    ['explicit false is allowed', 'normal', 'PUT', `${A}/albums/wc2026/1`, false, a.token, true],
    ['second album numeric-string ID is allowed', 'normal', 'PUT', `${A}/albums/paniniwc2026/00`, false, a.token, true],
    ['valid full album map / migration is allowed', 'normal', 'PUT', `${A}/albums/wc2026`, {'1': false, '3': true}, a.token, true],
    ['legacy cards read is allowed', 'normal', 'GET', `${A}/cards`, undefined, a.token, true],
    ['legacy numeric-list shape remains readable/writeable', 'normal', 'PUT', `${A}/cards`, [null, true, false], a.token, true],
    ['own user deletion remains allowed', 'normal', 'DELETE', A, undefined, a.token, true],
    ['username rejects boolean', 'validation', 'PUT', `${A}/username`, true, a.token, false],
    ['username rejects object', 'validation', 'PUT', `${A}/username`, {name: 'Alice'}, a.token, false],
    ['username rejects blank', 'validation', 'PUT', `${A}/username`, '', a.token, false],
    ['username rejects whitespace-only', 'validation', 'PUT', `${A}/username`, '   ', a.token, false],
    ['username rejects tabs-only', 'validation', 'PUT', `${A}/username`, '\t\t\t', a.token, false],
    ['username rejects below UI minimum', 'validation', 'PUT', `${A}/username`, 'ab', a.token, false],
    ['username rejects 65 characters', 'validation', 'PUT', `${A}/username`, 'a'.repeat(65), a.token, false],
    ['username rejects oversized value', 'validation', 'PUT', `${A}/username`, 'a'.repeat(4096), a.token, false],
    ['whole-user write cannot bypass username maximum', 'validation', 'PUT', A, {username: 'a'.repeat(65)}, a.token, false],
    ['sticker rejects string true', 'validation', 'PUT', `${A}/albums/wc2026/1`, 'true', a.token, false],
    ['sticker rejects number', 'validation', 'PUT', `${A}/albums/wc2026/1`, 1, a.token, false],
    ['sticker rejects nested object', 'validation', 'PUT', `${A}/albums/wc2026/1`, {collected: true}, a.token, false],
    ['album rejects scalar', 'validation', 'PUT', `${A}/albums/wc2026`, true, a.token, false],
    ['albums rejects scalar', 'validation', 'PUT', `${A}/albums`, true, a.token, false],
    ['user record rejects scalar', 'validation', 'PUT', A, 'broken', a.token, false],
    ['unexpected profile fields rejected', 'validation', 'PUT', `${A}/role`, 'admin', a.token, false],
    ['unsupported album rejected', 'validation', 'PUT', `${A}/albums/not-published/1`, true, a.token, false],
    ['legacy sticker rejects object', 'validation', 'PUT', `${A}/cards/1`, {collected: true}, a.token, false],
    ['whole-album write cannot bypass ID whitelist', 'validation', 'PUT', `${A}/albums/wc2026`, {'1': false, '433': true}, a.token, false],
    ['mixed valid/invalid ID update is denied atomically', 'validation', 'PATCH', `${A}/albums/wc2026`, {'1': false, '433': true}, a.token, false],
  ];
  const catalogues = {};
  for (const album of ['wc2026', 'paniniwc2026', 'onepiece', 'harrypotter2024', 'harrypotterquidditch2024', 'dc']) {
    const data = JSON.parse(fs.readFileSync(path.join(__dirname, `../lib/data/albums/${album}.json`), 'utf8').replace(/^\uFEFF/, ''));
    const ids = data.stickers.map(sticker => String(sticker.id));
    assert.equal(new Set(ids).size, ids.length);
    catalogues[album] = ids;
    cases.push([`all ${ids.length} ${album} catalogue IDs are allowed`, 'normal', 'PUT', `${A}/albums/${album}`, Object.fromEntries(ids.map((id, i) => [id, i % 2 === 0])), a.token, true]);
  }
  cases.push(['all legacy catalogue IDs are allowed', 'normal', 'PUT', `${A}/cards`, Object.fromEntries(catalogues.wc2026.map(id => [id, true])), a.token, true]);
  for (const id of ['VT269', 'VT270A', 'VT272B', 'VT275', 'VT285', 'VT286', 'VT288', 'VT290', 'VT291', 'VT291A', 'VT0271', 'VT271x', 'vt271', '271', 'VD271']) {
    cases.push([`reject unknown DC ID ${id}`, 'validation', 'PUT', `${A}/albums/dc/${id}`, true, a.token, false]);
  }
  cases.push(['DC rejects non-boolean ownership', 'validation', 'PUT', `${A}/albums/dc/VT271`, 'true', a.token, false]);
  cases.push(['DC explicit false is allowed', 'normal', 'PUT', `${A}/albums/dc/VT271`, false, a.token, true]);
  cases.push(['other user cannot write DC', 'isolation', 'PUT', `${A}/albums/dc/VT271`, true, b.token, false]);
  for (const id of ['VD384', 'VD397', 'VD411', 'VD414', 'VD421', 'VD428', 'VD436', 'VD441', 'VD390A', 'VT396', 'VS385', 'vd385', '385', 'VD0385', 'VD385x']) {
    cases.push([`reject unknown Harry Potter ID ${id}`, 'validation', 'PUT', `${A}/albums/harrypotter2024/${id}`, true, a.token, false]);
  }
  cases.push(['Harry Potter rejects non-boolean ownership', 'validation', 'PUT', `${A}/albums/harrypotter2024/VD385`, 'true', a.token, false]);
  cases.push(['Harry Potter explicit false is allowed', 'normal', 'PUT', `${A}/albums/harrypotter2024/VD385`, false, a.token, true]);
  cases.push(['other user cannot write Harry Potter', 'isolation', 'PUT', `${A}/albums/harrypotter2024/VD385`, true, b.token, false]);
  for (const id of ['VD390', 'VD391', 'VD392A', 'VT392', 'VT409', 'VT414', 'VT429', 'VT432', 'VT435', 'VT437', 'VT442', 'VT444', 'VT0396', 'VT396x', 'vt396']) {
    cases.push([`reject unknown Quidditch ID ${id}`, 'validation', 'PUT', `${A}/albums/harrypotterquidditch2024/${id}`, true, a.token, false]);
  }
  cases.push(['Quidditch rejects non-boolean ownership', 'validation', 'PUT', `${A}/albums/harrypotterquidditch2024/VT396`, 'true', a.token, false]);
  cases.push(['Quidditch explicit false is allowed', 'normal', 'PUT', `${A}/albums/harrypotterquidditch2024/VT396`, false, a.token, true]);
  cases.push(['other user cannot write Quidditch', 'isolation', 'PUT', `${A}/albums/harrypotterquidditch2024/VT396`, true, b.token, false]);
  cases.push(['Quidditch rejects mixed edition update', 'validation', 'PATCH', `${A}/albums/harrypotterquidditch2024`, {VT396: true, VD385: true}, a.token, false]);
  for (const id of ['VS325', 'VS327', 'VS328', 'VS330', 'VS337', 'VS345', 'VS362', 'VS365', 'VS366', 'VS370', 'VS375', 'VS380', 'VS503', 'VS505', 'VS513', 'VS513A', 'vs331', '331', 'VS0331', 'VS331x']) {
    cases.push([`reject unknown One Piece ID ${id}`, 'validation', 'PUT', `${A}/albums/onepiece/${id}`, true, a.token, false]);
  }
  cases.push(['One Piece rejects non-boolean ownership', 'validation', 'PUT', `${A}/albums/onepiece/VS331`, 'true', a.token, false]);
  cases.push(['One Piece explicit false is allowed', 'normal', 'PUT', `${A}/albums/onepiece/VS331`, false, a.token, true]);
  cases.push(['other user cannot write One Piece', 'isolation', 'PUT', `${A}/albums/onepiece/VS331`, true, b.token, false]);
  cases.push(['One Piece mixed valid/invalid update is denied atomically', 'validation', 'PATCH', `${A}/albums/onepiece`, {VS331: true, VS330: true}, a.token, false]);
  for (const id of ['0', '00', '01', '-1', '1e2', '1x', '1 ', ' 1', '433', '999', 'FWC1', 'NOT_A_REAL_STICKER']) {
    for (const location of [`${A}/albums/wc2026`, `${A}/cards`]) {
      cases.push([`reject unknown ID ${JSON.stringify(id)} in ${location.endsWith('/cards') ? 'legacy cards' : 'wc2026'}`, 'validation', 'PUT', `${location}/${id}`, false, a.token, false]);
    }
  }
  const prefixes = new Set(catalogues.paniniwc2026.filter(id => id !== '00').map(id => id.replace(/[0-9]+$/, '')));
  const invalidPanini = ['0', '000', '1', 'MEX01', 'MEX-1', 'MEX1x', 'mex1', 'ZZZ1', 'FWC20', 'CC13', 'NOT_A_REAL_STICKER'];
  for (const prefix of prefixes) invalidPanini.push(`${prefix}0`, `${prefix}21`);
  for (const id of invalidPanini) {
    assert.ok(!catalogues.paniniwc2026.includes(id));
    cases.push([`reject unknown Panini ID ${id}`, 'validation', 'PUT', `${A}/albums/paniniwc2026/${id}`, true, a.token, false]);
  }
  // Deletions remain supported for owners.
  const residuals = [
    ['own username deletion remains allowed', 'limit', 'DELETE', `${A}/username`, undefined, a.token, true],
    ['own sticker deletion remains allowed', 'limit', 'DELETE', `${A}/albums/wc2026/1`, undefined, a.token, true],
  ];
  const baseline = {rules: {users: {$uid: {
    '.read': 'auth != null && auth.uid == $uid',
    '.write': 'auth != null && auth.uid == $uid',
  }}}};
  const current = JSON.parse(fs.readFileSync(path.join(__dirname, '../database.rules'), 'utf8').replace(/^\uFEFF/, ''));
  for (const [name, rules] of [['baseline', baseline], ['current', current]]) {
    const uploaded = await request('PUT', '.settings/rules', rules, 'owner');
    if (uploaded.status !== 200) console.error('Local rule compilation:', JSON.stringify(uploaded.value));
    assert.equal(uploaded.status, 200, `${name} rules must compile`);
    const actualRules = await request('GET', '.settings/rules', undefined, 'owner');
    assert.deepEqual(actualRules.value, rules);
    const rulesHash = crypto.createHash('sha256').update(JSON.stringify(rules)).digest('hex');
    for (const [label, group, method, location, value, token, expectedAllowed] of [...cases, ...residuals]) {
      assert.equal((await request('PUT', '', fixture, 'owner')).status, 200);
      const response = await request(method, location, value, token);
      assert.ok([200, 401, 403].includes(response.status), `${name}: unexpected HTTP status for ${label}`);
      const allowed = response.status === 200;
      const row = {rules: name, label, group, allowed, expectedAllowed, secureOutcome: allowed === expectedAllowed, status: response.status, rulesHash};
      results.push(row);
      assert.equal(allowed, group === 'validation' && name === 'baseline' ? true : expectedAllowed, `${name}: ${label}`);
      if (label.startsWith('mixed-owner')) {
        assert.equal((await request('GET', `${A}/username`, undefined, 'owner')).value, 'Alice');
        assert.equal((await request('GET', `${B}/username`, undefined, 'owner')).value, 'Bob');
      }
      if (name === 'current' && label.startsWith('mixed valid/invalid')) {
        assert.equal((await request('GET', `${A}/albums/wc2026/1`, undefined, 'owner')).value, true);
        assert.equal((await request('GET', `${A}/albums/wc2026/433`, undefined, 'owner')).value, null);
      }
    }
    // A real partially-created account must be able to finish profile setup.
    await request('PUT', A, {albums: {wc2026: {'1': true}}}, 'owner');
    assert.equal((await request('PUT', `${A}/albums/wc2026/2`, false, a.token)).status, 200);
    assert.equal((await request('PUT', `${A}/username`, 'Alice', a.token)).status, 200);
    assert.equal((await request('GET', `${A}/albums/wc2026/1`, undefined, a.token)).value, true);
    assert.equal((await request('GET', `${A}/albums/wc2026/2`, undefined, a.token)).value, false);
    if (name === 'current') {
      const guest = await account('guest', true);
      const target = `deletionRequests/${guest.uid}`;
      const timestamp = {requestedAt: {'.sv': 'timestamp'}};
      assert.equal((await request('PUT', target, timestamp, null)).status, 401);
      assert.equal((await request('PUT', target, timestamp, a.token)).status, 401);
      for (const invalid of [{}, {requestedAt: 'now'}, {requestedAt: 0}, {requestedAt: Date.now() + 60000}, {requestedAt: Date.now(), email: 'injected@example.test'}]) {
        assert.equal((await request('PUT', target, invalid, guest.token)).status, 401);
      }
      assert.equal((await request('PUT', target, timestamp, guest.token)).status, 200, 'Authenticated guests can request deletion');
      const saved = await request('GET', target, undefined, guest.token);
      assert.ok(Number.isSafeInteger(saved.value.requestedAt));
      assert.equal((await request('GET', target, undefined, a.token)).status, 401);
      assert.equal((await request('GET', 'deletionRequests', undefined, guest.token)).status, 401);
      assert.equal((await request('PUT', target, timestamp, guest.token)).status, 401, 'Requests are immutable');
      assert.equal((await request('DELETE', target, undefined, guest.token)).status, 401);
      const marker = `deletedAccounts/${a.uid}`;
      assert.equal((await request('PUT', marker, {status: 'processing'}, a.token)).status, 401);
      assert.equal((await request('PUT', marker, {startedAt: Date.now(), status: 'processing'}, 'owner')).status, 200);
      assert.equal((await request('GET', marker, undefined, a.token)).status, 401, 'Markers stay private');
      assert.equal((await request('GET', A, undefined, a.token)).status, 401);
      assert.equal((await request('PUT', `${A}/albums/wc2026/1`, true, a.token)).status, 401, 'Old tokens cannot recreate collection data');
      assert.equal((await request('PATCH', '', {[`${A}/username`]: 'Recreated'}, a.token)).status, 401);
      assert.equal((await request('PUT', `deletionRequests/${a.uid}`, timestamp, a.token)).status, 401);
      assert.equal((await request('GET', B, undefined, b.token)).status, 200, 'Other accounts are unaffected');
      console.log('Deletion requests: anonymous ownership, malformed/cross-account writes, immutability and deletion-marker isolation passed.');
    }
    const rows = results.filter(r => r.rules === name);
    console.log(`${name}: ${rows.length} cases; isolation failures ${rows.filter(r=>r.group==='isolation'&&!r.secureOutcome).length}; normal-flow failures ${rows.filter(r=>r.group==='normal'&&!r.secureOutcome).length}; validation gaps ${rows.filter(r=>r.group==='validation'&&!r.secureOutcome).length}; partial-profile repair passed`);
  }
  const output = path.join(__dirname, '../build/audit/step5a-security-results.json');
  fs.mkdirSync(path.dirname(output), {recursive: true});
  fs.writeFileSync(output, JSON.stringify({date: new Date().toISOString(), scope: 'local emulators only; two emulated Auth accounts; owner-supplied previous rules versus repository rules; live state not verified', results}, null, 2));
  console.log('No live Firebase accounts/data/rules were accessed or modified by these tests.');
}
main().catch(e => { console.error('Security audit failed:', e.stack); process.exitCode = 1; });
