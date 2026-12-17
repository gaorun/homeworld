import assert from 'node:assert/strict';
import test from 'node:test';
import { greet } from './index.ts';

test('greet returns a greeting', () => {
  assert.equal(greet('homeworld'), 'Hello, homeworld!');
});

test('greet supports uppercase', () => {
  assert.equal(greet('homeworld', { uppercase: true }), 'HELLO, HOMEWORLD!');
});
