const express = require('express');
const db = require('../db');
const { HttpError } = require('../errors');
const { requireAuth, requireAdmin } = require('../middleware/auth');
const { TYPE_IMAGES } = require('../seed');

const router = express.Router();

const TYPES = [
  'Light Cone',
  'Stellar Jade',
  'Trailblaze Power',
  'Relics',
  'Credits',
  'Honkai Star Rail Pass',
];

function validate(body, { partial = false } = {}) {
  const out = {};
  const has = (k) => body[k] !== undefined;

  if (!partial || has('name')) {
    const name = String(body.name ?? '').trim();
    if (name.length < 3) throw new HttpError(400, 'Name must be at least 3 characters.');
    out.name = name;
  }
  if (!partial || has('type')) {
    if (!TYPES.includes(body.type)) {
      throw new HttpError(400, `Type must be one of: ${TYPES.join(', ')}.`);
    }
    out.type = body.type;
  }
  if (!partial || has('description')) {
    const description = String(body.description ?? '').trim();
    if (description.length < 10) throw new HttpError(400, 'Description must be at least 10 characters.');
    out.description = description;
  }
  if (!partial || has('stock')) {
    const stock = Number(body.stock);
    if (!Number.isInteger(stock) || stock < 0) throw new HttpError(400, 'Stock must be an integer >= 0.');
    out.stock = stock;
  }
  if (!partial || has('price')) {
    const price = Number(body.price);
    if (!Number.isFinite(price) || price < 0) throw new HttpError(400, 'Price must be a number >= 0.');
    out.price = price;
  }
  if (has('image') || !partial) {
    const image = String(body.image ?? '').trim();
    // No image given: use the in-game icon for the product's type.
    const type = out.type ?? body.type;
    out.image = image || TYPE_IMAGES[type] || TYPE_IMAGES['Stellar Jade'];
  }
  return out;
}

function findOr404(id) {
  const r = db.data.resources.find((x) => x.id === id);
  if (!r) throw new HttpError(404, 'Product not found.');
  return r;
}

router.get('/types', (_req, res) => res.json({ types: TYPES }));

// GET /api/resources?type=Light%20Cone&q=jade
router.get('/', (req, res) => {
  let list = db.data.resources;
  const { type, q } = req.query;
  if (type) list = list.filter((r) => r.type === type);
  if (q) {
    const s = String(q).toLowerCase();
    list = list.filter(
      (r) =>
        r.name.toLowerCase().includes(s) ||
        r.type.toLowerCase().includes(s) ||
        r.description.toLowerCase().includes(s),
    );
  }
  res.json({ resources: list });
});

router.get('/:id', (req, res) => {
  res.json({ resource: findOr404(req.params.id) });
});

router.post('/', requireAuth, requireAdmin, (req, res) => {
  const resource = { id: db.newId('r'), ...validate(req.body ?? {}) };
  db.data.resources.push(resource);
  db.save();
  res.status(201).json({ resource });
});

router.put('/:id', requireAuth, requireAdmin, (req, res) => {
  const resource = findOr404(req.params.id);
  Object.assign(resource, validate(req.body ?? {}, { partial: true }));
  db.save();
  res.json({ resource });
});

router.delete('/:id', requireAuth, requireAdmin, (req, res) => {
  findOr404(req.params.id);
  db.data.resources = db.data.resources.filter((r) => r.id !== req.params.id);
  db.save();
  res.status(204).end();
});

module.exports = router;
module.exports.TYPES = TYPES;
