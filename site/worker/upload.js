// Takes in photographs for whoever draws a place, straight from the computers that find them, at the address they will have:
// PUT /place/<place>/photo/<id>.webp, or /place/<place>/aerial.tif for the one from straight above. It can only add a picture to a
// place that we have, never replace or delete.
//
// Each computer signs what it sends with a key of its own that never leaves it. Only the public halves are here, and they
// aren't secret. To shut one out, take its line away.
import { lists } from './list.js';

const KEYS = {
  'the-cloud': 'o2kioTNspYii7sex+rUJq8drkREne916IRiz/SGfzpk=',
  'the-aerial-thread': 'Bu7kB3TUIeUgGDHo87NV0/G5k5QRn+gmB+ma9Y1IUyQ=',
};
// What it takes. `most` is in bytes, and `begins` is how such a file starts.
const TAKEN = [
  // They have about 120,000
  { path: /^\/place\/([a-z0-9-]+)\/photo\/commons-\d+\.webp$/, most: 1_000_000, type: 'image/webp', begins: /^RIFF.{4}WEBP/s },
  // They have about 2 million. A Worker has 128 MB of memory, and the whole file is in it at once
  { path: /^\/place\/([a-z0-9-]+)\/aerial\.tif$/, most: 40_000_000, type: 'image/tiff', begins: /^II\*\0/ },
];
const MINUTES = 10; // for how long a signature is good

const said = (status, text) => new Response(`${text}\n`, { status, headers: { 'cache-control': 'no-store' } });
const bytes = (text) => Uint8Array.from(atob(text), (letter) => letter.charCodeAt(0));
const hex = (buffer) => [...new Uint8Array(buffer)].map((byte) => byte.toString(16).padStart(2, '0')).join('');

// Answers a PUT, or gives nothing if this isn't an address that takes one.
export async function upload(request, env, url, keys = KEYS) {
  const kind = TAKEN.find(({ path }) => path.test(url.pathname));
  if (!kind) return null;
  const [, slug] = url.pathname.match(kind.path);
  // authorization: Photo <name of the key>:<seconds since 1970>:<signature>
  const [, name, time, signature] = request.headers.get('authorization')?.match(/^Photo ([a-z-]+):(\d{10}):([A-Za-z0-9+/]{86}==)$/) || [];
  if (!name || !Object.hasOwn(keys, name) || Math.abs(Date.now() / 1000 - time) > MINUTES * 60) return said(401, 'Not signed');
  if (!(Number(request.headers.get('content-length')) <= kind.most)) return said(413, 'Too big');
  const picture = await request.arrayBuffer();
  if (picture.byteLength > kind.most) return said(413, 'Too big');
  const signed = `${url.pathname}\n${time}\n${hex(await crypto.subtle.digest('SHA-256', picture))}`;
  const key = await crypto.subtle.importKey('raw', bytes(keys[name]), 'Ed25519', false, ['verify']);
  if (!(await crypto.subtle.verify('Ed25519', key, bytes(signature), new TextEncoder().encode(signed)))) return said(401, 'Not signed');
  if (!kind.begins.test(new TextDecoder('latin1').decode(picture.slice(0, 12)))) return said(415, `Not ${kind.type}`);
  if (!(await lists(env))?.byId.has(slug)) return said(404, 'No such place');
  const kept = await env.BUILDS.put(url.pathname.slice(1), picture, {
    onlyIf: new Headers({ 'if-none-match': '*' }), // never over one that is there
    httpMetadata: { contentType: kind.type, cacheControl: 'public, max-age=3600' },
  });
  return kept ? said(201, 'Kept') : said(200, 'Already there');
}
