const fs = require('node:fs/promises');

async function readSource(source) {
  if (/^https?:\/\//.test(source)) {
    let response;
    for (let attempt = 1; ; attempt++) {
      try {
        response = await fetch(source, { signal: AbortSignal.timeout(30000) });
        break;
      } catch {
        if (attempt === 3) throw new Error(`Cannot read ${source}`);
      }
    }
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
