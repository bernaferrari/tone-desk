#!/usr/bin/env node
const fs = require('node:fs');
globalThis.toneDeskRead = path => fs.readFileSync(path === '-' ? 0 : path, 'utf8');
globalThis.toneDeskError = message => {
  console.error(message);
  process.exitCode = 64;
};
try {
  require('./engine.cjs');
} catch (error) {
  if (!error.syscall) throw error;
  toneDeskError(process.argv.includes('--json') ? JSON.stringify({error: error.message}) : error.message);
}
