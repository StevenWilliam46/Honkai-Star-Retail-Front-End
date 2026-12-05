const jwt = require('jsonwebtoken');
const { jwtSecret } = require('../config');
const db = require('../db');
const { HttpError } = require('../errors');

function requireAuth(req, _res, next) {
  const header = req.headers.authorization || '';
  const [scheme, token] = header.split(' ');
  if (scheme !== 'Bearer' || !token) {
    throw new HttpError(401, 'Missing token. Please log in.');
  }
  let payload;
  try {
    payload = jwt.verify(token, jwtSecret);
  } catch {
    throw new HttpError(401, 'Session expired or invalid token. Please log in again.');
  }
  const user = db.data.users.find((u) => u.id === payload.sub);
  if (!user) throw new HttpError(401, 'Account not found.');
  req.user = user;
  next();
}

function requireAdmin(req, _res, next) {
  if (req.user?.role !== 'admin') {
    throw new HttpError(403, 'Only admins can perform this action.');
  }
  next();
}

module.exports = { requireAuth, requireAdmin };
