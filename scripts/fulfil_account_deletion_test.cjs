const assert = require('node:assert/strict');
const {fulfilDeletion} = require('./fulfil_account_deletion.cjs');

async function main() {
  for (const failAt of [null, 'marker', 'disable', 'data', 'auth', 'request', 'complete']) {
    const state = {data: {username: 'Collector', albums: {wc2026: {'1': true}}, cards: {'1': true}},
      request: {requestedAt: 1234}, user: {email: 'owner@example.test', emailVerified: true}, marker: null};
    let remainingFailure = failAt;
    const call = step => { if (remainingFailure === step) { remainingFailure = null; throw new Error('Injected interruption'); } };
    const api = {
      read: async p => p.startsWith('deletedAccounts/') ? state.marker : state.request,
      user: async () => state.user,
      write: async (_, marker) => { call(marker.status === 'complete' ? 'complete' : 'marker'); state.marker = marker; },
      disable: async () => { call('disable'); assert.equal(state.marker.status, 'processing'); },
      remove: async p => {
        if (p.startsWith('users/')) { call('data'); state.data = null; }
        else { call('request'); state.request = null; }
      },
      deleteUser: async () => { call('auth'); assert.equal(state.data, null, 'Data must be deleted before Auth'); state.user = null; },
    };
    if (failAt) await assert.rejects(fulfilDeletion(api, 'test_uid'), /Injected interruption/);
    await fulfilDeletion(api, 'test_uid');
    assert.equal(state.data, null);
    assert.equal(state.user, null);
    assert.equal(state.request, null);
    assert.equal(state.marker.status, 'complete');
    assert.equal(await fulfilDeletion(api, 'test_uid'), 'Already complete');
  }
  const unsafe = {read: async () => null, user: async () => ({email: 'owner@example.test', emailVerified: true})};
  await assert.rejects(fulfilDeletion(unsafe, 'test_uid'), /No authenticated request/);
  await assert.rejects(fulfilDeletion(unsafe, 'test_uid', 'attacker@example.test'), /No authenticated request/);
  await assert.rejects(fulfilDeletion(unsafe, '../other-account'), /Invalid Firebase UID/);
  console.log('Deletion interruption, retry, ordering and ownership checks passed. No live data accessed.');
}
main().catch(error => { console.error(error); process.exitCode = 1; });
