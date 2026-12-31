import test from 'node:test';
import assert from 'node:assert/strict';
import { forget } from './list.js';
import { upload } from './upload.js';

const { publicKey, privateKey } = await crypto.subtle.generateKey('Ed25519', true, ['sign', 'verify']);
const base64 = (buffer) => btoa(String.fromCharCode(...new Uint8Array(buffer)));
const keys = { 'a-mac': base64(await crypto.subtle.exportKey('raw', publicKey)) };
const PICTURE = new TextEncoder().encode('RIFF....WEBPVP8 and so on');
const PATH = '/place/a-place/photo/commons-1.webp';
const ABOVE = '/place/a-place/aerial.tif';
const places = { features: [{ id: 'a-place', geometry: { coordinates: [0, 51] }, properties: { name: 'A Place', country: 'England', organisations: [] } }] };

async function send({ path = PATH, picture = PICTURE, signedPath = path, signed = picture, key = 'a-mac', late = 0, files = {} } = {}) {
  forget();
  const time = Math.floor(Date.now() / 1000) - late;
  const hash = Buffer.from(await crypto.subtle.digest('SHA-256', signed)).toString('hex');
  const signature = await crypto.subtle.sign('Ed25519', privateKey, new TextEncoder().encode(`${signedPath}\n${time}\n${hash}`));
  const lists = { 'places.geojson': places, 'organisations.json': { organisations: [] } };
  const env = {
    BUILDS: {
      get: async (name) => (lists[name] ? { httpEtag: name, body: null, json: async () => lists[name] } : null),
      put: async (name, body, { onlyIf }) => (onlyIf.get('if-none-match') === '*' && name in files ? null : (files[name] = body)),
    },
  };
  const url = new URL(path, 'https://openheritage.uk');
  const headers = { authorization: `Photo ${key}:${time}:${base64(signature)}`, 'content-length': String(picture.length) };
  return upload(new Request(url, { method: 'PUT', body: picture, headers }), env, url, keys);
}

test('a signed photograph is kept once, and never replaced', async () => {
  const files = {};
  assert.equal((await send({ files })).status, 201);
  assert.deepEqual(Object.keys(files), ['place/a-place/photo/commons-1.webp']);
  const first = files['place/a-place/photo/commons-1.webp'];
  assert.equal((await send({ files, picture: new TextEncoder().encode('RIFF....WEBPanother') })).status, 200);
  assert.equal(files['place/a-place/photo/commons-1.webp'], first);
});

test('a photograph from straight above can be larger, and is kept once', async () => {
  const files = {};
  const picture = new Uint8Array(2_000_000);
  picture.set(new TextEncoder().encode('II*\0'));
  assert.equal((await send({ files, path: ABOVE, picture })).status, 201);
  assert.equal((await send({ files, path: ABOVE, picture })).status, 200);
  assert.equal(files[ABOVE.slice(1)].byteLength, 2_000_000);
});

test('nothing else is kept', async () => {
  const files = {};
  const wrong = [
    [{ key: 'another' }, 401],
    [{ late: 3600 }, 401],
    [{ late: -3600 }, 401],
    [{ signed: new Uint8Array(3) }, 401],
    [{ signedPath: '/place/a-place/photo/commons-2.webp' }, 401],
    [{ picture: new TextEncoder().encode('<html></html>') }, 415],
    [{ picture: new Uint8Array(1_000_001) }, 413],
    [{ path: '/place/nowhere/photo/commons-1.webp' }, 404],
    [{ path: ABOVE }, 415],
    [{ path: ABOVE, picture: new Uint8Array(40_000_001) }, 413],
  ];
  for (const [what, status] of wrong) assert.equal((await send({ files, ...what })).status, status, JSON.stringify(what).slice(0, 80));
  for (const path of ['/place/a-place/photo/photos.csv', '/place/a-place/latest.json', '/places.geojson', '/place/a-place/photo/commons-1-small.webp', '/place/a-place/aerial.jpg'])
    assert.equal(await send({ files, path }), null);
  assert.deepEqual(files, {});
});
