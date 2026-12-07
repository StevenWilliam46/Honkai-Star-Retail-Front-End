const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../db');
const { jwtSecret, jwtExpiresIn } = require('../config');
const { HttpError } = require('../errors');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();
const EMAIL_RE = /^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$/;

function publicUser(u) {
  return { id: u.id, name: u.name, email: u.email, role: u.role, createdAt: u.createdAt };
}

function issueToken(u) {
  return jwt.sign({ sub: u.id, role: u.role }, jwtSecret, { expiresIn: jwtExpiresIn });
}

router.post('/register', async (req, res) => {
  const name = String(req.body?.name ?? '').trim();
  const email = String(req.body?.email ?? '').trim().toLowerCase();
  const password = String(req.body?.password ?? '');

  if (name.length < 3) throw new HttpError(400, 'Name must be at least 3 characters.');
  if (!EMAIL_RE.test(email)) throw new HttpError(400, 'Invalid email format.');
  if (password.length < 8) throw new HttpError(400, 'Password must be at least 8 characters.');
  if (!/[A-Z]/.test(password) || !/[0-9]/.test(password)) {
    throw new HttpError(400, 'Password must contain an uppercase letter and a number.');
  }
  if (db.data.users.some((u) => u.email === email)) {
    throw new HttpError(409, 'Email is already registered.');
  }

  const user = {
    id: db.newId('u'),
    name,
    email,
    passwordHash: await bcrypt.hash(password, 10),
    role: 'user',
    createdAt: new Date().toISOString(),
  };
  db.data.users.push(user);
  db.save();

  res.status(201).json({ token: issueToken(user), user: publicUser(user) });
});

router.post('/login', async (req, res) => {
  const email = String(req.body?.email ?? '').trim().toLowerCase();
  const password = String(req.body?.password ?? '');
  if (!email || !password) throw new HttpError(400, 'Email and password are required.');

  const user = db.data.users.find((u) => u.email === email);
  const ok = user && (await bcrypt.compare(password, user.passwordHash));
  if (!ok) throw new HttpError(401, 'Incorrect email or password.');

  res.json({ token: issueToken(user), user: publicUser(user) });
});

router.get('/me', requireAuth, (req, res) => {
  res.json({ user: publicUser(req.user) });
});

// PATCH /api/auth/me  { name }  -> update the signed-in user's display name
router.patch('/me', requireAuth, (req, res) => {
  const name = String(req.body?.name ?? '').trim();
  if (name.length < 3) throw new HttpError(400, 'Name must be at least 3 characters.');
  if (name.length > 40) throw new HttpError(400, 'Name must be at most 40 characters.');
  req.user.name = name;
  db.save();
  res.json({ user: publicUser(req.user) });
});

module.exports = router;
