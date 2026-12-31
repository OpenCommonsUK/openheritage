import test from 'node:test';
import assert from 'node:assert/strict';
import { finished, keep } from './keep.mjs';

const DAY = 86400e3;
const NOW = Date.parse('2026-12-31T12:00:00Z');

// A bucket that remembers what it was asked. `days` is how long ago each version was sent.
function bucket(days) {
  const files = new Map();
  for (const [version, ago] of Object.entries(days))
    for (const name of ['css/a.css', 'js/a.js']) files.set(`site/${version}/${name}`, NOW - ago * DAY);
  return {
    files,
    puts: 0,
    versions: () => [...new Set([...files.keys()].map((key) => key.split('/')[1]))].sort().join(' '),
    list: async () => [...files].map(([key, sent]) => ({ key, last_modified: new Date(sent).toISOString() })),
    async put(key) {
      this.puts++;
      files.set(key, NOW);
    },
    delete: async (keys) => keys.forEach((key) => files.delete(key)),
  };
}
const files = { 'css/a.css': 'a', 'js/a.js': 'a' };

test('a version is kept for a week after it was replaced, and the newest three always', () => {
  const ago = (days) => Object.fromEntries(Object.entries(days).map(([version, n]) => [version, NOW - n * DAY]));
  assert.deepEqual(finished(ago({ a: 90, b: 80, c: 70 }), NOW), []);
  assert.deepEqual(finished(ago({ a: 90, b: 80, c: 70, d: 60 }), NOW), ['a']);
  assert.deepEqual(finished(ago({ a: 90, b: 0, c: 0, d: 0 }), NOW), []); // a was live until today
  assert.deepEqual(finished(ago({ a: 90, b: 8, c: 6, d: 1, e: 0 }), NOW), ['a']);
});

test('a new version is sent, and one that is there already is not', async () => {
  const empty = bucket({});
  await keep(empty, 'a', files, NOW);
  assert.deepEqual([...empty.files.keys()], ['site/a/css/a.css', 'site/a/js/a.js']);
  const there = bucket({ a: 2, b: 1 });
  await keep(there, 'b', files, NOW);
  assert.equal(there.puts, 0);
});

test('a version that was only half sent, or that comes back, is sent again', async () => {
  const half = bucket({ a: 1 });
  half.files.delete('site/a/js/a.js');
  await keep(half, 'a', files, NOW);
  assert.equal(half.puts, 2);
  const back = bucket({ a: 90, b: 80, c: 70, d: 60 });
  await keep(back, 'a', files, NOW);
  assert.equal(back.versions(), 'a c d');
});
