const assert = require('node:assert/strict');
const { spawnSync } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const test = require('node:test');

function run(text) {
  const file = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'prices-')), 'prices.txt');
  fs.writeFileSync(file, text);
  const { status, stdout, stderr } = spawnSync(process.execPath, ['src/cli.js', file], { encoding: 'utf8' });
  return [status, stdout, stderr];
}
test('totals', () => {
  assert.deepEqual(run('1.25\n2.50\n-0.25\n'), [0, 'Prices: 3 ; Total: 3.50\n', '']);
  assert.deepEqual(run('1.005\n'), [0, 'Prices: 1 ; Total: 1.01\n', '']);
  assert.deepEqual(run('-1.005\n'), [0, 'Prices: 1 ; Total: -1.01\n', '']);
  assert.deepEqual(run('\n5\n\n'), [0, 'Prices: 1 ; Total: 5.00\n', '']);
  assert.deepEqual(run(''), [0, 'Prices: 0 ; Total: 0.00\n', '']);
});
test('errors', () => {
  assert.deepEqual(run('1\nabc\n'), [1, '', 'Invalid price: abc\n']);
  assert.equal(spawnSync(process.execPath, ['src/cli.js']).status, 2);
});
