const express = require('express');
const cors = require('cors');
const { notFound, errorHandler } = require('./errors');

const API_INDEX = {
  name: 'Honkai Star Retail API',
  version: require('../package.json').version,
  status: 'ok',
  auth: 'Protected endpoints need the header "Authorization: Bearer <token>" from /api/auth/login.',
  endpoints: [
    { method: 'GET', path: '/api/health', access: 'public', description: 'Health check' },
    { method: 'POST', path: '/api/auth/register', access: 'public', description: 'Create an account {name, email, password}' },
    { method: 'POST', path: '/api/auth/login', access: 'public', description: 'Log in {email, password}' },
    { method: 'GET', path: '/api/auth/me', access: 'user', description: 'Current user' },
    { method: 'PATCH', path: '/api/auth/me', access: 'user', description: 'Change display name {name}' },
    { method: 'GET', path: '/api/resources', access: 'public', description: 'List products (?type=&q=)' },
    { method: 'GET', path: '/api/resources/types', access: 'public', description: 'List product types' },
    { method: 'GET', path: '/api/resources/:id', access: 'public', description: 'Product details' },
    { method: 'POST', path: '/api/resources', access: 'admin', description: 'Create a product' },
    { method: 'PUT', path: '/api/resources/:id', access: 'admin', description: 'Update a product' },
    { method: 'DELETE', path: '/api/resources/:id', access: 'admin', description: 'Delete a product' },
    { method: 'POST', path: '/api/orders', access: 'user', description: 'Checkout {items: [{resourceId, quantity}]}' },
    { method: 'GET', path: '/api/orders', access: 'user', description: 'Own orders (admins see all)' },
    { method: 'GET', path: '/api/orders/:id', access: 'user', description: 'Order details' },
    { method: 'POST', path: '/api/orders/:id/cancel', access: 'user', description: 'Cancel a Pending order' },
    { method: 'PATCH', path: '/api/orders/:id/status', access: 'admin', description: 'Change order status {status}' },
    { method: 'GET', path: '/api/stats', access: 'admin', description: 'Dashboard statistics' },
  ],
};

function createApp() {
  const app = express();
  app.use(cors());
  app.use(express.json({ limit: '1mb' }));

  // API index: what the server offers (GET / redirects here)
  app.get('/', (_req, res) => res.redirect('/api'));
  app.get('/api', (_req, res) => res.json(API_INDEX));
  app.get('/api/health', (_req, res) => res.json({ status: 'ok', time: new Date().toISOString() }));
  app.use('/api/auth', require('./routes/auth'));
  app.use('/api/resources', require('./routes/resources'));
  app.use('/api/orders', require('./routes/orders'));
  app.use('/api/stats', require('./routes/stats'));

  app.use(notFound);
  app.use(errorHandler);
  return app;
}

module.exports = { createApp };
