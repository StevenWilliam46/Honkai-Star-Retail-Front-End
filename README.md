# Honkai Star Retail

A mobile shop app for **Honkai: Star Rail** in-game items, built for the
*Lab Mobile Hybrid Solution* course. Players can browse and buy items such as
Light Cones, Stellar Jade, Relics, Credits, Trailblaze Power and Star Rail
Passes. Admins manage the stock and process orders.

The app is written in **Flutter**. It talks to a **Node.js + Express** REST API
in [`backend/`](backend/). The UI follows the look of the game: a dark starfield
background, gold accents, cut-corner panels, and 3/4/5-star rarity colors.

## Features

**Trailblazer (user)**
- Register and log in. The session is kept with a JWT token.
- Browse the Supply Shop: search, filter by item type, and see a featured
  5-star item.
- View item details, then add items to the cart with a stock check.
- Check out. A 10% tax is added and the stock is reduced on the server.
- Follow orders in the Journey Log (Pending → Processing → Completed) and
  cancel orders that are still pending.
- See the Passenger Card profile: Trailblaze Level with an EXP bar, spending
  stats, a collection of purchased items and recent orders. Users can also
  change their display name.

**Conductor (admin)**
- Depot dashboard: product count, stock levels, revenue and best sellers.
- Add, edit and delete products. If no image is given, the product gets the
  in-game icon for its type.
- Process orders: move them to Processing or Completed, or cancel them.

## Tech stack

| Part | Technology |
|------|------------|
| Front End | Flutter (Dart 3.11), `provider` for state, `http`, `shared_preferences` |
| Back End  | Node.js 18+, Express 5, `jsonwebtoken`, `bcryptjs`, JSON-file storage |
| Testing   | `flutter_test` (front end), `node:test` (back end) |

## Project structure

```
.
├── lib/
│   ├── main.dart                 # App entry, providers, login gate
│   ├── models/                   # User, Resource, CartItem, Order, AdminStats
│   ├── services/                 # ApiClient + Auth/Resource/Cart/Order services
│   ├── routes/                   # Named routes and navigation helpers
│   ├── theme/                    # Colors, typography, shapes (AppTheme)
│   ├── widgets/                  # Shared UI: panels, buttons, product card, nav bar
│   └── screens/
│       ├── login_screen.dart, register_screen.dart
│       ├── home_screen.dart      # User tabs: Shop, Cart, Orders, Profile
│       ├── catalog_screen.dart, cart_screen.dart
│       ├── purchase_screen.dart, profile_screen.dart
│       └── admin/                # Admin tabs: Depot, Orders, product form
├── backend/                      # REST API (see backend/README.md)
│   ├── src/                      # app, routes, middleware, seed data
│   └── test/                     # API tests
├── test/                         # Flutter widget tests
└── android/ ios/ web/ windows/ macos/ linux/   # Platform folders
```

## Getting started

### Requirements
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.11 or newer)
- [Node.js](https://nodejs.org/) 18 or newer

> Install the Flutter SDK in a folder **without spaces** in its path
> (for example `C:\flutter`). A path with spaces breaks the native-asset
> build step used by `flutter test` and by desktop and mobile builds.

### 1. Start the back end

```bash
cd backend
npm install
npm start            # http://localhost:3000/api
```

The database (`backend/data/db.json`) is created with sample data the first
time the server starts. Run `npm run seed` to reset it.

### 2. Run the app

```bash
flutter pub get
flutter run -d chrome        # or: windows, an Android emulator, a phone
```

The app finds the API automatically:
- `http://localhost:3000/api` on web, desktop and the iOS simulator
- `http://10.0.2.2:3000/api` on the Android emulator

On a physical phone, pass your computer's IP address:

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:3000/api
```

### Demo accounts

| Role  | Email            | Password  |
|-------|------------------|-----------|
| Admin | admin@honkai.com | Admin123! |
| User  | user@honkai.com  | User1234! |

## API

The full list of endpoints is in [`backend/README.md`](backend/README.md).
You can also open http://localhost:3000/api while the server is running.

## Tests

```bash
cd backend && npm test       # API tests
flutter test                 # Flutter widget tests
```

## Contribution

This project was built as a team:

| Name | Role | Responsibilities |
|------|------|------------------|
| **Steven William** | Front End | Flutter app: UI/UX design, screens, navigation, state management and connecting the app to the API |
| **Jason Nathaneil** | Back End | REST API: authentication, products, cart and checkout, orders, admin statistics and data storage |

## Credits

Item icons and Light Cone art are loaded from the community asset mirror
[Mar-7th/StarRailRes](https://github.com/Mar-7th/StarRailRes).
Honkai: Star Rail and its assets belong to HoYoverse. This is a non-commercial
student project and is not affiliated with HoYoverse.
