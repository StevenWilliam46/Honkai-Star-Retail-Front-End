// Simple JSON-file storage.
// Data is loaded into memory once, and every change is written back to disk
// (write to a temp file then rename, so the file is never corrupted if the process dies).
const fs = require('fs');
const path = require('path');
const { dbFile } = require('./config');
const { buildSeed, migrateResources } = require('./seed');

let state = null;

function load() {
  if (state) return state;
  if (fs.existsSync(dbFile)) {
    state = JSON.parse(fs.readFileSync(dbFile, 'utf8'));
    if (migrateResources(state)) save();
  } else {
    state = buildSeed();
    save();
  }
  return state;
}

function save() {
  fs.mkdirSync(path.dirname(dbFile), { recursive: true });
  const tmp = `${dbFile}.tmp`;
  fs.writeFileSync(tmp, JSON.stringify(state, null, 2));
  fs.renameSync(tmp, dbFile);
}

function reset() {
  state = buildSeed();
  save();
}

function newId(prefix) {
  return `${prefix}-${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`;
}

module.exports = {
  get data() {
    return load();
  },
  save,
  reset,
  newId,
};
