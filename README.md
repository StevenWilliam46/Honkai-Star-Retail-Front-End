# 🚂 Honkai Star Retail

**Honkai Star Retail** is a mobile shop app for **Honkai: Star Rail** in-game items, made for the *Lab Mobile Hybrid Solution* course. Instead of a plain list of products, the app feels like a menu from the game itself. Players, called Trailblazers, can:

- 🛒 browse the **Supply Shop** for Light Cones, Stellar Jade, Relics, Credits, Trailblaze Power and Star Rail Passes,
- 🎟️ add items to the **Train Cargo** (cart) and **check out** with a live stock check,
- 🧾 follow every order in the **Journey Log**, from *Awaiting Confirmation* to *Completed*,
- 🪪 show off their **Passenger Card**: Trailblaze Level, spending stats and a collection of everything they bought.

Admins, called Conductors, get a **Depot dashboard** to manage products, watch stock and process orders.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart_3.11-0175C2?logo=dart&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?logo=javascript&logoColor=black)
![Node.js](https://img.shields.io/badge/Node.js_18+-339933?logo=nodedotjs&logoColor=white)
![Express](https://img.shields.io/badge/Express_5-000000?logo=express&logoColor=white)
![JWT](https://img.shields.io/badge/JWT-000000?logo=jsonwebtokens&logoColor=white)
![REST API](https://img.shields.io/badge/REST_API-JSON-D9B871)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Windows-131B2F)

![Honkai Star Retail: sign in, Supply Shop and Passenger Card](docs/screenshots/hero.jpg)

---

## ✨ Features

### Sign in & register
- One sign-in screen with a **User / Admin** switch.
- **Demo accounts** you can tap to fill in the form.
- New Trailblazers can **register** with their name, email and password. Passwords need at least 8 characters, an uppercase letter and a number.
- The session is saved with a **JWT token**, so you stay signed in after closing the app.

### Supply Shop
- A **featured banner** shows the most valuable 5-star item that is still in stock.
- **Search** and **filter by type**: Light Cone, Stellar Jade, Trailblaze Power, Relics, Credits and Star Rail Pass.
- Every card uses real **in-game art** and the game's **rarity colors**: gold for 5★, purple for 4★, blue for 3★.
- Tap **+** to add an item straight to the cart, or open the **details sheet** to read the description, see the stock and choose a quantity.
- Items with low stock are marked, and sold-out items turn grey with a **SOLD OUT** label.

![Supply Shop and item details](docs/screenshots/shop.jpg)

### Train Cargo (cart) & Journey Log (orders)
- Change quantities or remove items. The app never lets you add more than the stock left.
- The total shows the **subtotal, 10% tax and grand total**.
- At **checkout** the server checks the stock of every item first. If one item is short, nothing is bought, so an order is never half-filled.
- The **Journey Log** counts orders by status and lets you filter them. Each order expands to show its items.
- Orders that are still *Awaiting Confirmation* can be **cancelled**, and their stock goes back to the shop.

![Cart and order history](docs/screenshots/cart-orders.jpg)

### Passenger Card (profile)
- A card in the style of an **Astral Express** pass, with the Trailblazer's initials, role and Passenger ID. Tap the ID to copy it.
- **Trailblaze Level** goes up every 2 orders, and an **EXP bar** shows how close the next level is.
- **Stats**: number of orders, items bought and total spent.
- **Collection**: every item you have bought, with its art and quantity.
- **Recent orders**, with a shortcut to the full Journey Log.
- **Edit your display name** with the pencil button.
- Pull down to refresh.

<p align="center"><img src="docs/screenshots/profile.jpg" alt="Passenger Card profile" width="300" /></p>

### Conductor Panel (admin)
- **Depot dashboard**: revenue from completed orders, total and pending orders, product count, low-stock warning and the **top 5 best sellers**.
- **Add, edit and delete** products. If an admin leaves the image empty, the product gets the in-game icon for its type.
- **Process orders**: move them to *Processing*, then *Completed*, or cancel them. The **Orders** tab shows a badge with the number of pending orders.
- The admin profile shows a short overview instead of the shopping stats.

![Admin dashboard and order processing](docs/screenshots/admin.jpg)

### Design
- **Dark starfield** background with gold accents, cut-corner panels and glowing borders, inspired by the game's menus.
- **Rarity colors** are used everywhere: cards, the cart, the collection and order thumbnails.
- The layout adapts to the screen: the shop grid shows **2 columns on phones, 3 on tablets and 4 on wide screens**.

---

## 🛠️ Languages & technologies

### Programming languages

| Language | Where it is used | What it does |
|---|---|---|
| **Dart** | `lib/`, `test/` | The whole mobile app: screens, widgets, state, API calls, and widget tests |
| **JavaScript (Node.js)** | `backend/src/`, `backend/test/` | The REST API built with Express, and its tests |
| **JSON** | `backend/data/db.json`, API requests and responses | Data storage and the format the app and the API use to talk |
| **YAML** | `pubspec.yaml`, `analysis_options.yaml` | Flutter project settings, packages and lint rules |
| **Kotlin, Swift, C++** | `android/`, `ios/`, `windows/`, `linux/`, `macos/` | Small platform launchers made by Flutter. They only start the app |

### Frameworks & libraries

| Part | Technology |
|---|---|
| Mobile app | **Flutter** (Material 3, dark theme) |
| State management | **provider** (`ChangeNotifier` services for auth, products, cart and orders) |
| Networking | **http**: one `ApiClient` that adds the JWT token and turns errors into readable messages |
| Saved session | **shared_preferences**: keeps the login token on the device |
| Backend | **Express 5** with **cors** |
| Security | **jsonwebtoken** for login tokens and **bcryptjs** for hashing passwords |
| Database | A **JSON file** (`backend/data/db.json`), written safely through a temporary file so it never gets corrupted |
| Item art | In-game icons and Light Cone art from [Mar-7th/StarRailRes](https://github.com/Mar-7th/StarRailRes) |
| Testing | **flutter_test** and Node's built-in **node:test** |

### Tools

| Tool | Used for |
|---|---|
| **Git & GitHub** | Version control and hosting the code |
| **VS Code** | Code editor, with the Flutter and Dart extensions |
| **Flutter SDK** | Running, testing and building the app (`flutter run`, `flutter test`, `flutter build`) |
| **npm** | Installing and running the backend |
| **Google Chrome** | Running the app on the web while developing |

---

## 🧩 How it works

```
        Flutter app (Android · iOS · Web · Windows)
   screens ─▶ services (provider) ─▶ ApiClient
                         │
                         │  HTTP + JSON, "Authorization: Bearer <token>"
                         ▼
          ┌───────────────────────────────┐
          │  Express REST API  :3000      │
          │  /auth  /resources  /orders   │
          │  /stats                       │
          └───────────────┬───────────────┘
                          │  read / write
                          ▼
              backend/data/db.json
           (users · resources · orders)
```

1. When the app starts, it reads the saved token and asks `/api/auth/me` who is signed in. Users go to the shop, admins go to the Depot.
2. The **services** (`AuthService`, `ResourceService`, `CartService`, `OrderService`) load data from the API and tell the screens to redraw when it changes.
3. The **cart lives in the app** until checkout. Then the app sends the items to `POST /api/orders`.
4. The server checks the stock of **every item first**, then lowers the stock and saves the order with a 10% tax. If any item is short, nothing changes.
5. Admins move orders forward. Cancelling an order puts its stock back.

### Order status flow

```
  Pending (Awaiting Confirmation) ──▶ Processing ──▶ Completed
          │                               │
          └──────────▶ Cancelled ◀────────┘
```

Users can cancel only *Pending* orders. Admins can cancel *Pending* or *Processing* orders.

### Item rarity

Rarity comes from the price, like item tiers in a gacha game:

| Rarity | Price | Color |
|---|---|---|
| ★★★★★ | Rp 250,000 and up | Gold |
| ★★★★ | Rp 50,000 – 249,999 | Purple |
| ★★★ | below Rp 50,000 | Blue |

### Project structure

```
├── lib/
│   ├── main.dart                  # App entry, providers, sign-in gate
│   ├── models/                    # User, Resource, CartItem, Order, AdminStats
│   ├── services/                  # ApiClient + Auth / Resource / Cart / Order services
│   ├── routes/                    # Named routes and navigation helpers
│   ├── theme/                     # Colors, text styles, cut-corner shapes (AppTheme)
│   ├── widgets/                   # Shared UI: panels, buttons, product card, bottom bar
│   └── screens/
│       ├── login_screen.dart      # Sign in (User / Admin)
│       ├── register_screen.dart   # Create an account
│       ├── home_screen.dart       # User tabs: Shop · Cart · Orders · Profile
│       ├── catalog_screen.dart    # Supply Shop + item details sheet
│       ├── cart_screen.dart       # Train Cargo + checkout
│       ├── purchase_screen.dart   # Journey Log (order history)
│       ├── profile_screen.dart    # Passenger Card
│       └── admin/                 # Depot dashboard, product form, order processing
├── backend/
│   ├── src/
│   │   ├── server.js, app.js      # Starts the API, lists the endpoints at /api
│   │   ├── routes/                # auth, resources, orders, stats
│   │   ├── middleware/auth.js     # Checks the token and the admin role
│   │   ├── db.js                  # JSON-file storage
│   │   └── seed.js                # Starter products and demo accounts
│   └── test/                      # API tests
├── test/                          # Flutter widget tests
├── docs/screenshots/              # Images used in this README
└── android/ ios/ web/ windows/ macos/ linux/   # Platform launchers
```

### Data

The API keeps three collections in `backend/data/db.json`:

| Collection | Contents |
|---|---|
| `users` | Name, email, hashed password, role (`user` or `admin`) and join date |
| `resources` | Products: name, type, description, stock, price and image |
| `orders` | Who ordered, the items (with name, price and image at the time of purchase), subtotal, tax, total and status |

---

## 🚀 Getting started

### Requirements
- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart 3.11 or newer
- [Node.js](https://nodejs.org/) 18 or newer

> ⚠ Install the Flutter SDK in a folder **without spaces**, for example `C:\flutter`. A path with spaces breaks the native-asset build step used by `flutter test` and by desktop and mobile builds.

### 1. Start the backend

```bash
cd backend
npm install
npm start            # http://localhost:3000/api
```

The first start creates `backend/data/db.json` with sample products and the demo accounts. Open **http://localhost:3000/api** to see every endpoint.

Other commands:

```bash
npm run dev          # restart automatically when a file changes
npm run seed         # reset the database to the sample data
npm test             # run the API tests
```

### 2. Run the app

```bash
flutter pub get
flutter run -d chrome        # or: windows, an Android emulator, or a phone
```

The app finds the API by itself:

| Where the app runs | API address |
|---|---|
| Web, Windows, iOS simulator | `http://localhost:3000/api` |
| Android emulator | `http://10.0.2.2:3000/api` |
| A real phone | pass your computer's IP, see below |

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:3000/api
```

### Demo accounts

| Role | Email | Password |
|---|---|---|
| Admin (Conductor) | `admin@honkai.com` | `Admin123!` |
| User (Trailblazer) | `user@honkai.com` | `User1234!` |

---

## 📡 REST API

Base URL: `http://localhost:3000/api`. Endpoints marked **user** or **admin** need the header `Authorization: Bearer <token>` from `/auth/login`.

| Method | Endpoint | Access | Description |
|---|---|---|---|
| GET | `/` | public | List of all endpoints |
| GET | `/health` | public | Health check |
| POST | `/auth/register` | public | Create an account: `{ name, email, password }` → `{ token, user }` |
| POST | `/auth/login` | public | Sign in: `{ email, password }` → `{ token, user }` |
| GET | `/auth/me` | user | The signed-in user |
| PATCH | `/auth/me` | user | Change the display name: `{ name }` |
| GET | `/resources?type=&q=` | public | Products, filtered by type or a search word |
| GET | `/resources/types` | public | Product types |
| GET | `/resources/{id}` | public | One product |
| POST | `/resources` | admin | Add a product: `{ name, type, description, stock, price, image? }` |
| PUT | `/resources/{id}` | admin | Edit a product (any of the fields above) |
| DELETE | `/resources/{id}` | admin | Delete a product |
| POST | `/orders` | user | Check out: `{ items: [{ resourceId, quantity }] }` |
| GET | `/orders` | user | Users get their own orders, admins get every order |
| GET | `/orders/{id}` | user | One order |
| POST | `/orders/{id}/cancel` | user | Cancel a *Pending* order and return its stock |
| PATCH | `/orders/{id}/status` | admin | Move an order: `{ status }` |
| GET | `/stats` | admin | Numbers for the Depot dashboard |

Errors always look like `{ "message": "..." }`:

| Status | Meaning |
|---|---|
| `400` | Invalid input, e.g. `{ "message": "Password must be at least 8 characters." }` |
| `401` | Not signed in, wrong password, or the token has expired |
| `403` | Only admins can do this |
| `404` | Product, order or endpoint not found |
| `409` | Conflict: email already registered, not enough stock, or a status change that is not allowed |

More details are in [`backend/README.md`](backend/README.md).

---

## 🧪 Tests

```bash
cd backend && npm test    # API: sign-in, register, product CRUD, checkout & cancel, name change
flutter test              # App: widget tests
```

---

## 🎨 Customizing

- **Products and demo accounts**: edit `backend/src/seed.js`, then run `npm run seed` in `backend/`. ⚠ This erases every order and account that was created.
- **Product images**: use any image URL, or leave it empty to use the in-game icon for the product's type.
- **Colors and fonts**: change them in `lib/theme/app_theme.dart`.
- **Tax rate**: `taxRate` in `backend/src/config.js` and in `CartService` (`lib/services/services.dart`). Keep both the same.
- **Trailblaze Level speed**: `_ordersPerLevel` in `lib/screens/profile_screen.dart`.

## 🔒 Before going live

- Set a long random `JWT_SECRET` for the backend. Without it the server uses a development key and prints a warning.
- Change the demo account passwords, or remove the accounts from `seed.js`.
- Run the API behind HTTPS and point the app to it with `--dart-define=API_URL=...`.

---

## 👥 Contribution

This project was built by a team of two:

| Name | Role | Responsibilities |
|---|---|---|
| **Steven William** | 🎨 Front End | Flutter app: UI/UX design, screens, navigation, state management and connecting the app to the API |
| **Jason Nathaneil** | ⚙️ Back End | REST API: authentication, products, checkout, orders, admin statistics and data storage |

---

## 📜 Credits

Item icons and Light Cone art come from the community asset mirror [Mar-7th/StarRailRes](https://github.com/Mar-7th/StarRailRes).
*Honkai: Star Rail* and all of its names and art belong to **HoYoverse**. This is a non-commercial student project and is not affiliated with or endorsed by HoYoverse.

> All accounts, orders and prices in this repository are **sample data**.
