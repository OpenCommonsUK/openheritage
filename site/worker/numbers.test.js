import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { numbered } from '../public/js/numbers.js';

const built = readFileSync(new URL('../public/js/built.js', import.meta.url), 'utf8'),
  shader = built.slice(built.indexOf('const FS = `'), built.indexOf('`;', built.indexOf('const FS = `')));

test('a place without a material still gets a shader that browsers can read', () => {
  assert.match(shader, /vMat-LONG/);
  for (const mats of [[], ['glass', 'longgrass']]) {
    const words = numbered(shader, mats);
    assert.doesNotMatch(words, /--/);
    assert.doesNotMatch(words, /vMat-[A-Z]/); // a material that numbers.js doesn't list
  }
  assert.equal(numbered('abs(vMat-LONG)<.5', ['glass', 'longgrass']), 'abs(vMat-(1.))<.5');
});
