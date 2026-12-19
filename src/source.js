const fs = require('node:fs/promises');

async function readSource(source) {
  if (/^https?:\/\//.test(source)) {
    const response = await fetch(source);
    if (!response.ok) throw new Error(`Cannot read ${source}: HTTP ${response.status}`);
    return response.text();
  }
  try {
    return await fs.readFile(source, 'utf8');
  } catch {
    throw new Error(`Cannot read ${source}`);
  }
}
module.exports = { readSource };
