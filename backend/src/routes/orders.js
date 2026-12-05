const express = require('express');
const db = require('../db');
const { taxRate } = require('../config');
const { HttpError } = require('../errors');
const { requireAuth, requireAdmin } = require('../middleware/auth');

const router = express.Router();

const STATUSES = ['Pending', 'Processing', 'Completed', 'Cancelled'];
// Status transitions allowed for admins
const NEXT = {
  Pending: ['Processing', 'Cancelled'],
  Processing: ['Completed', 'Cancelled'],
  Completed: [],
  Cancelled: [],
};

router.use(requireAuth);

// POST /api/orders  body: { items: [{ resourceId, quantity }] }
// Checkout: check stock for every item first, then deduct (all or nothing).
router.post('/', (req, res) => {
  const items = req.body?.items;
  if (!Array.isArray(items) || items.length === 0) {
    throw new HttpError(400, 'Cart is empty.');
  }

  // Merge duplicate items
  const wanted = new Map();
  for (const it of items) {
    const qty = Number(it?.quantity);
    if (!it?.resourceId || !Number.isInteger(qty) || qty < 1) {
      throw new HttpError(400, 'Each item needs a resourceId and a quantity >= 1.');
    }
    wanted.set(it.resourceId, (wanted.get(it.resourceId) || 0) + qty);
  }

  const lines = [];
  for (const [resourceId, quantity] of wanted) {
    const r = db.data.resources.find((x) => x.id === resourceId);
    if (!r) throw new HttpError(404, `Product ${resourceId} not found.`);
    if (r.stock < quantity) {
      throw new HttpError(409, `Not enough stock for "${r.name}" (${r.stock} left).`);
    }
    lines.push({ resource: r, quantity });
  }

  for (const { resource, quantity } of lines) resource.stock -= quantity;

  const orderItems = lines.map(({ resource, quantity }) => ({
    resourceId: resource.id,
    name: resource.name,
    type: resource.type,
    image: resource.image,
    price: resource.price,
    quantity,
    subtotal: resource.price * quantity,
  }));
  const subtotal = orderItems.reduce((s, i) => s + i.subtotal, 0);
  const tax = Math.round(subtotal * taxRate);

  const now = new Date();
  const order = {
    id: `PO-${now.toISOString().slice(0, 10).replace(/-/g, '')}-${db.newId('').slice(1).toUpperCase()}`,
    userId: req.user.id,
    userName: req.user.name,
    items: orderItems,
    subtotal,
    tax,
    total: subtotal + tax,
    status: 'Pending',
    createdAt: now.toISOString(),
    updatedAt: now.toISOString(),
  };
  db.data.orders.unshift(order);
  db.save();

  res.status(201).json({ order });
});

// GET /api/orders -> user: own orders, admin: all orders
router.get('/', (req, res) => {
  const all = db.data.orders;
  const orders = req.user.role === 'admin' ? all : all.filter((o) => o.userId === req.user.id);
  res.json({ orders });
});

router.get('/:id', (req, res) => {
  const order = db.data.orders.find((o) => o.id === req.params.id);
  if (!order || (req.user.role !== 'admin' && order.userId !== req.user.id)) {
    throw new HttpError(404, 'Order not found.');
  }
  res.json({ order });
});

// Users may cancel their own orders while still Pending
router.post('/:id/cancel', (req, res) => {
  const order = db.data.orders.find((o) => o.id === req.params.id);
  if (!order || (req.user.role !== 'admin' && order.userId !== req.user.id)) {
    throw new HttpError(404, 'Order not found.');
  }
  if (order.status !== 'Pending') {
    throw new HttpError(409, 'Only Pending orders can be cancelled.');
  }
  cancel(order);
  db.save();
  res.json({ order });
});

// Admin updates an order's status
router.patch('/:id/status', requireAdmin, (req, res) => {
  const order = db.data.orders.find((o) => o.id === req.params.id);
  if (!order) throw new HttpError(404, 'Order not found.');
  const status = req.body?.status;
  if (!STATUSES.includes(status)) {
    throw new HttpError(400, `Status must be one of: ${STATUSES.join(', ')}.`);
  }
  if (!NEXT[order.status].includes(status)) {
    throw new HttpError(409, `Cannot change status from ${order.status} to ${status}.`);
  }
  if (status === 'Cancelled') {
    cancel(order);
  } else {
    order.status = status;
    order.updatedAt = new Date().toISOString();
  }
  db.save();
  res.json({ order });
});

// Cancel an order and restore stock
function cancel(order) {
  for (const it of order.items) {
    const r = db.data.resources.find((x) => x.id === it.resourceId);
    if (r) r.stock += it.quantity;
  }
  order.status = 'Cancelled';
  order.updatedAt = new Date().toISOString();
}

module.exports = router;
