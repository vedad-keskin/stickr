import fs from 'node:fs';
import path from 'node:path';
import { createHash } from 'node:crypto';

// Angular autoCsp cannot run with prerendering. Hash the final static HTML instead.
const out = path.resolve('dist/stickr-web/browser');
for (const name of fs.readdirSync(out, { recursive: true })) {
  if (!name.endsWith('.html')) continue;
  const file = path.join(out, name);
  const html = fs.readFileSync(file, 'utf8');
  const hashes = [...html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/g)]
    .filter(match => match[1].trim())
    .map(match => `'sha256-${createHash('sha256').update(match[1]).digest('base64')}'`);
  const policy = `script-src 'self' ${[...new Set(hashes)].join(' ')}; object-src 'none'; base-uri 'self'`;
  fs.writeFileSync(file, html.replace('<head>', `<head><meta http-equiv="Content-Security-Policy" content="${policy}">`));
}
