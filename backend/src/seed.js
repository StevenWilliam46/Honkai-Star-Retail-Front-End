const bcrypt = require('bcryptjs');

const img = (seed) => `https://picsum.photos/seed/${seed}/600/450`;

function buildSeed() {
  const now = new Date().toISOString();
  return {
    users: [
      {
        id: 'u-1',
        name: 'Trailblazer Admin',
        email: 'admin@honkai.com',
        passwordHash: bcrypt.hashSync('Admin123!', 10),
        role: 'admin',
        createdAt: now,
      },
      {
        id: 'u-2',
        name: 'March Seventh',
        email: 'user@honkai.com',
        passwordHash: bcrypt.hashSync('User1234!', 10),
        role: 'user',
        createdAt: now,
      },
    ],
    resources: [
      {
        id: 'r-1',
        name: 'Void Ranger Light Cone',
        type: 'Light Cone',
        description:
          'A Light Cone for The Hunt path. Boosts ATK and grants a follow-up attack after marking an enemy.',
        stock: 15,
        image: img('hsr-lc-voidranger'),
        price: 299000,
      },
      {
        id: 'r-2',
        name: 'Stellar Jade Pack (160)',
        type: 'Stellar Jade',
        description: 'Premium currency for Warps. Contains 160 Stellar Jade, enough for one Warp.',
        stock: 999,
        image: img('hsr-jade-160'),
        price: 29900,
      },
      {
        id: 'r-3',
        name: 'Trailblaze Power Refill',
        type: 'Trailblaze Power',
        description: 'Instantly restores 60 Trailblaze Power for clearing Calyxes and Caverns.',
        stock: 50,
        image: img('hsr-tbpower'),
        price: 19900,
      },
      {
        id: 'r-4',
        name: 'Cavern of Corrosion Relic Set',
        type: 'Relics',
        description: 'A rare Relic set from the Cavern of Corrosion. Significantly boosts character stats.',
        stock: 8,
        image: img('hsr-relic-cavern'),
        price: 149000,
      },
      {
        id: 'r-5',
        name: 'Credits Bundle (10,000)',
        type: 'Credits',
        description: 'Credits for leveling up and ascending characters and Light Cones.',
        stock: 500,
        image: img('hsr-credits'),
        price: 9900,
      },
      {
        id: 'r-6',
        name: 'Star Rail Pass x10',
        type: 'Honkai Star Rail Pass',
        description: 'Ten Warp passes for the standard banner. Ready for your next ten-pull.',
        stock: 100,
        image: img('hsr-pass-10'),
        price: 299000,
      },
      {
        id: 'r-7',
        name: 'Eon Blade Light Cone',
        type: 'Light Cone',
        description: 'A 5-star Light Cone for the Destruction path. Massive damage multiplier.',
        stock: 3,
        image: img('hsr-lc-eonblade'),
        price: 599000,
      },
      {
        id: 'r-8',
        name: 'Stellar Jade Pack (1600)',
        type: 'Stellar Jade',
        description: 'A large pack of 1600 Stellar Jade, equal to 10 Warps plus a bonus.',
        stock: 999,
        image: img('hsr-jade-1600'),
        price: 249000,
      },
    ],
    orders: [],
  };
}

module.exports = { buildSeed };

// `npm run seed` -> reset the database to the initial data
if (require.main === module) {
  const db = require('./db');
  db.reset();
  console.log('Database reset to the initial data.');
}
