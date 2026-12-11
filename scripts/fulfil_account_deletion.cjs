const path = require('node:path');
const assert = require('node:assert/strict');

const project = 'pack-vault-be672';
const database = 'https://pack-vault-be672-default-rtdb.europe-west1.firebasedatabase.app';

/** Operator-only: request ownership must have been verified before execution. */
async function fulfilDeletion(api, uid, verifiedEmail) {
  assert.match(uid, /^[A-Za-z0-9_-]{1,128}$/, 'Invalid Firebase UID');
  const marker = await api.read(`deletedAccounts/${uid}`);
  if (marker?.status === 'complete') return 'Already complete';
  const request = await api.read(`deletionRequests/${uid}`);
  const user = await api.user(uid);
  const authenticatedRequest = Number.isSafeInteger(request?.requestedAt) && request.requestedAt > 0;
  const verifiedMailbox = user?.emailVerified === true && verifiedEmail &&
    user.email?.toLowerCase() === verifiedEmail.toLowerCase();
  if (!authenticatedRequest && !verifiedMailbox && marker?.status !== 'processing') {
    throw new Error('No authenticated request. Verify the linked mailbox independently before using --verified-email. A UID or incoming From header is not ownership proof.');
  }
  // A private marker blocks old tokens/queued writes before any destructive step.
  await api.write(`deletedAccounts/${uid}`, {startedAt: marker?.startedAt ?? Date.now(), status: 'processing'});
  if (user) await api.disable(uid);
  await api.remove(`users/${uid}`);
  if (user) await api.deleteUser(uid);
  await api.remove(`deletionRequests/${uid}`);
  await api.write(`deletedAccounts/${uid}`, {startedAt: marker?.startedAt ?? Date.now(), status: 'complete'});
  return 'Cloud account and collection data deleted';
}

async function productionApi() {
  // Use the operator's existing CLI login. No service-account key is needed.
  const cliRoot = path.join(process.env.APPDATA ?? '', 'npm/node_modules/firebase-tools/lib');
  const auth = require(path.join(cliRoot, 'auth'));
  const owner = auth.getAllAccounts().find(a => a.user.email === 'vedad.ribery@gmail.com');
  if (!owner) throw new Error('Run firebase login:add with the project owner account first.');
  const tokens = await auth.getAccessToken(owner.tokens.refresh_token, []);
  if (!tokens.access_token || tokens.access_token === owner.tokens.refresh_token) {
    throw new Error('Firebase CLI access expired. Run firebase login --reauth with the project owner account.');
  }
  async function request(url, method, body) {
    const response = await fetch(url, {method, signal: AbortSignal.timeout(20000),
      headers: {Authorization: `Bearer ${tokens.access_token}`, 'Content-Type': 'application/json'},
      ...(body === undefined ? {} : {body: JSON.stringify(body)}),
    });
    const result = await response.json();
    if (!response.ok) throw new Error(`Firebase request failed (${response.status}): ${result.error?.message ?? 'Request rejected'}`);
    return result;
  }
  const dbUrl = location => `${database}/${location}.json`;
  const authUrl = operation => `https://identitytoolkit.googleapis.com/v1/projects/${project}/accounts:${operation}`;
  return {
    read: location => request(dbUrl(location), 'GET'),
    write: (location, value) => request(dbUrl(location), 'PUT', value),
    remove: location => request(dbUrl(location), 'DELETE'),
    user: async uid => (await request(authUrl('lookup'), 'POST', {localId: [uid]})).users?.[0] ?? null,
    disable: uid => request(authUrl('update'), 'POST', {localId: uid, disableUser: true, validSince: String(Math.floor(Date.now() / 1000))}),
    deleteUser: uid => request(authUrl('delete'), 'POST', {localId: uid}),
  };
}

async function main() {
  const args = process.argv.slice(2);
  if (!args.length || args.includes('--help')) {
    console.log('Manual operator tool: --list | --uid UID [--confirm UID] [--verified-email ADDRESS]. See docs/account-deletion.md.');
    return;
  }
  const value = key => args[args.indexOf(key) + 1];
  const api = await productionApi();
  if (args.includes('--list')) {
    const requests = await api.read('deletionRequests') ?? {};
    const markers = await api.read('deletedAccounts') ?? {};
    console.log(JSON.stringify({pending: requests, interrupted: Object.fromEntries(
      Object.entries(markers).filter(([, marker]) => marker.status === 'processing'))}, null, 2));
    return;
  }
  if (!args.includes('--uid')) throw new Error('Use --list, or --uid UID for a read-only preview. See docs/account-deletion.md.');
  const uid = value('--uid');
  assert.match(uid, /^[A-Za-z0-9_-]{1,128}$/, 'Invalid Firebase UID');
  if (!args.includes('--confirm')) {
    const user = await api.user(uid);
    console.log(JSON.stringify({project, uid, email: user?.email ?? null,
      hasAuthenticatedRequest: !!await api.read(`deletionRequests/${uid}`),
      stage: await api.read(`deletedAccounts/${uid}`),
      action: 'Preview only. No data changed.'}, null, 2));
    return;
  }
  assert.equal(value('--confirm'), uid, '--confirm must repeat the UID exactly');
  const verifiedEmail = args.includes('--verified-email') ? value('--verified-email') : undefined;
  console.log(await fulfilDeletion(api, uid, verifiedEmail));
}

module.exports = {fulfilDeletion};
if (require.main === module) main().catch(error => { console.error(error.message); process.exitCode = 1; });
