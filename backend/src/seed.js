const bcrypt = require('bcryptjs');

// Item icons and Light Cone art from the game, served by the community
// asset mirror at github.com/Mar-7th/StarRailRes (CORS-enabled, so Flutter web can load them).
const ASSET_BASE = 'https://raw.githubusercontent.com/Mar-7th/StarRailRes/master';
const asset = (path) => `${ASSET_BASE}/${path}`;

const ICONS = {
  stellarJade: asset('icon/item/900001.png'),
  credit: asset('icon/item/2.png'),
  trailblazePower: asset('icon/item/11.png'),
  starRailPass: asset('icon/item/101.png'),
  starRailSpecialPass: asset('icon/item/102.png'),
  lightCone: (id) => asset(`image/light_cone_preview/${id}.png`),
  relicSet: (id) => asset(`icon/relic/${id}.png`),
};

/// Default image per product type, used when an admin leaves the image field empty.
const TYPE_IMAGES = {
  'Light Cone': ICONS.lightCone(23001),
  'Stellar Jade': ICONS.stellarJade,
  'Trailblaze Power': ICONS.trailblazePower,
  Relics: ICONS.relicSet(102),
  Credits: ICONS.credit,
  'Honkai Star Rail Pass': ICONS.starRailPass,
};

function seedResources() {
  return [
    {
      id: 'r-1',
      name: 'In the Night',
      type: 'Light Cone',
      description:
        "A 5-star Light Cone for The Hunt path. Raises CRIT Rate, and the wearer's Basic ATK and Skill DMG grow with their SPD.",
      stock: 15,
      image: ICONS.lightCone(23001),
      price: 299000,
    },
    {
      id: 'r-2',
      name: 'Stellar Jade Pack (160)',
      type: 'Stellar Jade',
      description: 'Premium currency for Warps. Contains 160 Stellar Jade, enough for one Warp.',
      stock: 999,
      image: ICONS.stellarJade,
      price: 29900,
    },
    {
      id: 'r-3',
      name: 'Trailblaze Power Refill',
      type: 'Trailblaze Power',
      description: 'Instantly restores 60 Trailblaze Power for clearing Calyxes and Caverns.',
      stock: 50,
      image: ICONS.trailblazePower,
      price: 19900,
    },
    {
      id: 'r-4',
      name: 'Musketeer of Wild Wheat Relic Set',
      type: 'Relics',
      description:
        'A Cavern of Corrosion Relic set. 2-piece: ATK +12%. 4-piece: SPD +6% and Basic ATK DMG +10%.',
      stock: 8,
      image: ICONS.relicSet(102),
      price: 149000,
    },
    {
      id: 'r-5',
      name: 'Credits Bundle (10,000)',
      type: 'Credits',
      description: 'Credits for leveling up and ascending characters and Light Cones.',
      stock: 500,
      image: ICONS.credit,
      price: 9900,
    },
    {
      id: 'r-6',
      name: 'Star Rail Pass x10',
      type: 'Honkai Star Rail Pass',
      description: 'Ten Star Rail Passes for the standard Stellar Warp. Ready for your next ten-pull.',
      stock: 100,
      image: ICONS.starRailPass,
      price: 299000,
    },
    {
      id: 'r-7',
      name: 'Something Irreplaceable',
      type: 'Light Cone',
      description:
        'A 5-star Light Cone for the Destruction path. Boosts ATK, restores HP after defeating an enemy or taking damage, and raises DMG dealt.',
      stock: 3,
      image: ICONS.lightCone(23002),
      price: 599000,
    },
    {
      id: 'r-8',
      name: 'Stellar Jade Pack (1600)',
      type: 'Stellar Jade',
      description: 'A large pack of 1600 Stellar Jade, equal to 10 Warps.',
      stock: 999,
      image: ICONS.stellarJade,
      price: 249000,
    },
  ];
}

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
    resources: seedResources(),
    orders: [],
  };
}

/// Older databases used random placeholder photos (picsum.photos) and two
/// made-up Light Cones. Swap those seed products to the in-game items above,
/// and give any other placeholder-photo product its type's in-game icon.
/// Products an admin has edited (a non-placeholder image) are left alone.
/// Returns true when something changed.
function migrateResources(state) {
  const isPlaceholder = (url) => /^https:\/\/picsum\.photos\//.test(url ?? '');
  const seeds = new Map(seedResources().map((r) => [r.id, r]));
  let changed = false;

  for (const r of state.resources ?? []) {
    if (!isPlaceholder(r.image)) continue;
    const seed = seeds.get(r.id);
    if (seed && /^https:\/\/picsum\.photos\/seed\/hsr-/.test(r.image)) {
      r.name = seed.name;
      r.description = seed.description;
      r.image = seed.image;
    } else {
      r.image = TYPE_IMAGES[r.type] ?? ICONS.stellarJade;
    }
    changed = true;
  }

  // Keep past orders' thumbnails in step with the product they refer to.
  const byId = new Map((state.resources ?? []).map((r) => [r.id, r]));
  for (const o of state.orders ?? []) {
    for (const it of o.items ?? []) {
      if (!isPlaceholder(it.image)) continue;
      const r = byId.get(it.resourceId);
      it.image = r?.image ?? TYPE_IMAGES[it.type] ?? ICONS.stellarJade;
      changed = true;
    }
  }
  return changed;
}

module.exports = { buildSeed, migrateResources, TYPE_IMAGES };

// `npm run seed` -> reset the database to the initial data
if (require.main === module) {
  const db = require('./db');
  db.reset();
  console.log('Database reset to the initial data.');
}
