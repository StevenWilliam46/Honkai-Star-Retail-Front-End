const express = require('express');
const db = require('../db');
const { requireAuth, requireAdmin } = require('../middleware/auth');

const router = express.Router();

// GET /api/stats -> summary for the admin dashboard
router.get('/', requireAuth, requireAdmin, (_req, res) => {
  const { resources, orders, users } = db.data;
  const active = orders.filter((o) => o.status !== 'Cancelled');

  const sold = new Map();
  for (const o of active) {
    for (const it of o.items) {
      sold.set(it.resourceId, {
        name: it.name,
        quantity: (sold.get(it.resourceId)?.quantity || 0) + it.quantity,
      });
    }
  }
  const topProducts = [...sold.entries()]
    .map(([resourceId, v]) => ({ resourceId, ...v }))
    .sort((a, b) => b.quantity - a.quantity)
    .slice(0, 5);

  res.json({
    totalResources: resources.length,
    inStock: resources.filter((r) => r.stock > 0).length,
    outOfStock: resources.filter((r) => r.stock === 0).length,
    lowStock: resources.filter((r) => r.stock > 0 && r.stock <= 5).length,
    totalUsers: users.filter((u) => u.role === 'user').length,
    totalOrders: orders.length,
    pendingOrders: orders.filter((o) => o.status === 'Pending').length,
    revenue: orders.filter((o) => o.status === 'Completed').reduce((s, o) => s + o.total, 0),
    potentialRevenue: active.reduce((s, o) => s + o.total, 0),
    topProducts,
  });
});

module.exports = router;
