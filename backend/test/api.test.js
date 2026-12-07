const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');

const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'hsr-api-'));
process.env.DB_FILE = path.join(tmpDir, 'db.json');

const { createApp } = require('../src/app');

let server;
let base;

before(async () => {
  server = createApp().listen(0);
  await new Promise((r) => server.once('listening', r));
  base = `http://127.0.0.1:${server.address().port}/api`;
});

after(() => {
  server.close();
  fs.rmSync(tmpDir, { recursive: true, force: true });
});

async function call(method, url, body, token) {
  const res = await fetch(base + url, {
    method,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  return { status: res.status, body: text ? JSON.parse(text) : null };
}

const login = async (email, password) =>
  (await call('POST', '/auth/login', { email, password })).body.token;

test('GET /api lists the endpoints', async () => {
  const r = await call('GET', '');
  assert.equal(r.status, 200);
  assert.equal(r.body.status, 'ok');
  assert.ok(r.body.endpoints.some((e) => e.path === '/api/auth/login'));
});

test('login fails with a wrong password', async () => {
  const r = await call('POST', '/auth/login', { email: 'user@honkai.com', password: 'salah' });
  assert.equal(r.status, 401);
});

test('register then /me', async () => {
  const r = await call('POST', '/auth/register', {
    name: 'Dan Heng',
    email: 'danheng@honkai.com',
    password: 'Abcdefg1',
  });
  assert.equal(r.status, 201);
  const me = await call('GET', '/auth/me', null, r.body.token);
  assert.equal(me.body.user.email, 'danheng@honkai.com');
  assert.equal(me.body.user.role, 'user');
  assert.equal(me.body.user.passwordHash, undefined);

  const dup = await call('POST', '/auth/register', {
    name: 'Dan Heng',
    email: 'danheng@honkai.com',
    password: 'Abcdefg1',
  });
  assert.equal(dup.status, 409);
});

test('regular user cannot add products', async () => {
  const token = await login('user@honkai.com', 'User1234!');
  const r = await call('POST', '/resources', { name: 'x' }, token);
  assert.equal(r.status, 403);
});

test('admin product CRUD', async () => {
  const token = await login('admin@honkai.com', 'Admin123!');
  const created = await call(
    'POST',
    '/resources',
    { name: 'Test Cone', type: 'Light Cone', description: 'A long description', stock: 2, price: 1000 },
    token,
  );
  assert.equal(created.status, 201);
  const id = created.body.resource.id;

  const upd = await call('PUT', `/resources/${id}`, { stock: 7 }, token);
  assert.equal(upd.body.resource.stock, 7);

  const del = await call('DELETE', `/resources/${id}`, null, token);
  assert.equal(del.status, 204);
  assert.equal((await call('GET', `/resources/${id}`)).status, 404);
});

test('checkout deducts stock, cancel restores it', async () => {
  const user = await login('user@honkai.com', 'User1234!');
  const admin = await login('admin@honkai.com', 'Admin123!');
  const before = (await call('GET', '/resources/r-7')).body.resource.stock;

  const tooMany = await call('POST', '/orders', { items: [{ resourceId: 'r-7', quantity: before + 1 }] }, user);
  assert.equal(tooMany.status, 409);

  const ok = await call('POST', '/orders', { items: [{ resourceId: 'r-7', quantity: 1 }] }, user);
  assert.equal(ok.status, 201);
  assert.equal(ok.body.order.total, ok.body.order.subtotal + ok.body.order.tax);
  assert.equal((await call('GET', '/resources/r-7')).body.resource.stock, before - 1);

  const mine = await call('GET', '/orders', null, user);
  assert.equal(mine.body.orders.length, 1);

  const bad = await call('PATCH', `/orders/${ok.body.order.id}/status`, { status: 'Completed' }, admin);
  assert.equal(bad.status, 409);

  const cancelled = await call('PATCH', `/orders/${ok.body.order.id}/status`, { status: 'Cancelled' }, admin);
  assert.equal(cancelled.body.order.status, 'Cancelled');
  assert.equal((await call('GET', '/resources/r-7')).body.resource.stock, before);

  const stats = await call('GET', '/stats', null, admin);
  assert.equal(stats.status, 200);
  assert.equal(stats.body.totalOrders, 1);
});

test('user can change their display name', async () => {
  const token = await login('user@honkai.com', 'User1234!');
  const bad = await call('PATCH', '/auth/me', { name: 'ab' }, token);
  assert.equal(bad.status, 400);

  const r = await call('PATCH', '/auth/me', { name: '  Stelle  ' }, token);
  assert.equal(r.status, 200);
  assert.equal(r.body.user.name, 'Stelle');
  const me = await call('GET', '/auth/me', null, token);
  assert.equal(me.body.user.name, 'Stelle');

  const anon = await call('PATCH', '/auth/me', { name: 'Nobody' });
  assert.equal(anon.status, 401);
});

test('seed products use in-game icons, and a new product without an image gets its type icon', async () => {
  const list = await call('GET', '/resources');
  assert.ok(list.body.resources.every((r) => r.image.includes('/StarRailRes/')));

  const admin = await login('admin@honkai.com', 'Admin123!');
  const r = await call(
    'POST',
    '/resources',
    { name: 'Credit Stack', type: 'Credits', description: 'Ten thousand credits.', stock: 1, price: 1000 },
    admin,
  );
  assert.equal(r.status, 201);
  assert.match(r.body.resource.image, /icon\/item\/2\.png$/);
});
