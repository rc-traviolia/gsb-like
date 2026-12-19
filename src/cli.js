const { parsePrices } = require('./parse.js');
const { formatReport } = require('./report.js');
const { readSource } = require('./source.js');
const { totalPrices } = require('./total.js');

async function main(args) {
  if (args.length !== 1) {
    console.error('Usage: node src/cli.js <file-or-url>');
    return 2;
  }
  try {
    const prices = parsePrices(await readSource(args[0]));
    console.log(formatReport(prices.length, totalPrices(prices)));
    return 0;
  } catch (error) {
    console.error(error.message);
    return 1;
  }
}
main(process.argv.slice(2)).then((code) => { process.exitCode = code; });
