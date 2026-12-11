import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { createHash } from 'node:crypto';
const out = path.resolve('dist/stickr-web/browser');
for (const [route, lang, heading] of [
  ['', 'en', 'Your collection. Your control.'], ['privacy', 'en', 'Privacy policy'],
  ['delete-account', 'en', 'Account deletion'], ['bs', 'bs', 'Vaša kolekcija. Vaša kontrola.'],
  ['bs/privacy', 'bs', 'Politika privatnosti'], ['bs/delete-account', 'bs', 'Brisanje računa'],
]) {
  const html = fs.readFileSync(path.join(out, route, 'index.html'), 'utf8');
  assert.ok(html.includes(`<html lang="${lang}">`), `${route}: language`);
  assert.ok(html.includes(heading), `${route}: rendered content`);
  assert.ok(html.includes('nightfall.project.info@gmail.com'), `${route}: working contact`);
  assert.ok(!html.includes('Congratulations') && !html.includes('app.html'), `${route}: no Angular starter`);
  const csp = html.match(/http-equiv="Content-Security-Policy" content="([^"]+)"/)?.[1];
  assert.ok(csp?.includes("script-src 'self'"), `${route}: script policy`);
  for (const script of html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/g)) {
    if (script[1].trim()) {
      assert.ok(csp.includes(`'sha256-${createHash('sha256').update(script[1]).digest('base64')}'`), `${route}: inline script allowed by hash`);
    }
  }
  if (route.endsWith('privacy')) {
    assert.ok(html.includes(lang === 'en' ? 'Guest access creates an anonymous Firebase' : 'Korištenje kao gost kreira anonimni Firebase'), 'Policy must be readable before JavaScript');
    assert.ok(html.includes('https://firebase.google.com/support/privacy'));
    assert.ok(html.includes(lang === 'en' ? 'Age and children’s privacy' : 'Dob i privatnost djece'));
    assert.ok(html.includes(lang === 'en' ? 'Stickr is intended for people aged 13 and over' : 'Stickr je namijenjen osobama od 13 godina i starijim'));
    assert.ok(!html.includes('intended audience includes children under 13') && !html.includes('publika Stickra uključuje djecu mlađu od 13'));
  }
  if (route.endsWith('delete-account')) {
    assert.ok(html.includes('mailto:nightfall.project.info@gmail.com?subject='));
    assert.ok(html.includes(encodeURIComponent(lang === 'en' ? 'Stickr account deletion request' : 'Zahtjev za brisanje Stickr računa')));
  }
  for (const match of html.matchAll(/(?:src|href)="([^"]+)"/g)) {
    const href = match[1].replaceAll('&amp;', '&');
    if (/^(https:|mailto:|data:|#)/.test(href) || href === '/') continue;
    const local = href.split('#')[0].split('?')[0].replace(/^\//, '');
    if (!local) continue;
    const resolved = path.resolve(out, local);
    assert.ok(resolved.startsWith(out + path.sep), 'Asset path must stay inside build');
    assert.ok(fs.existsSync(resolved) || fs.existsSync(path.join(resolved, 'index.html')), `${route}: missing ${local}`);
  }
}
const headers = JSON.parse(fs.readFileSync('vercel.json', 'utf8')).headers.flatMap(rule => rule.headers);
const headerPolicy = headers.find(header => header.key === 'Content-Security-Policy').value;
assert.ok(!/(?:^|;)\s*(?:default-src|script-src)\b/.test(headerPolicy), 'HTTP policy must not override inline script hashes');
for (const font of ['inter', 'orbitron']) {
  assert.ok(fs.statSync(path.join(out, `fonts/${font}.ttf`)).size > 10000);
  assert.ok(fs.existsSync(path.join(out, `fonts/OFL-${font}.txt`)));
}
console.log('Six pre-rendered pages, EN/BS content, local fonts/assets and email links verified.');
