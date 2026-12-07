# Honkai Star Retail — Backend (Node.js + Express)

REST API for the Honkai Star Retail Flutter app. Data is stored in a JSON file
(`data/db.json`), created automatically with seed data the first time the server starts.

## Running

```bash
cd backend
npm install
npm start          # http://localhost:3000/api
npm run dev        # auto-restart when files change
npm test           # API tests
npm run seed       # reset the database to the seed data
```

Open http://localhost:3000/api in a browser to see the list of endpoints.

Environment variables (optional): `PORT`, `JWT_SECRET`, `JWT_EXPIRES_IN`, `DB_FILE`.
Always set `JWT_SECRET` in production.

## Demo accounts

| Role  | Email              | Password    |
|-------|--------------------|-------------|
| Admin | admin@honkai.com   | Admin123!   |
| User  | user@honkai.com    | User1234!   |

## Endpoints

Protected endpoints need the header `Authorization: Bearer <token>`.

| Method | Path                         | Access | Description |
|--------|------------------------------|--------|-------------|
| GET    | /api                         | public | API index (list of endpoints) |
| GET    | /api/health                  | public | health check |
| POST   | /api/auth/register           | public | `{name, email, password}` → `{token, user}` |
| POST   | /api/auth/login              | public | `{email, password}` → `{token, user}` |
| GET    | /api/auth/me                 | user   | user from the token |
| PATCH  | /api/auth/me                 | user   | change display name `{name}` |
| GET    | /api/resources?type=&q=      | public | list products (filter by type / search) |
| GET    | /api/resources/types         | public | list product types |
| GET    | /api/resources/:id           | public | product details |
| POST   | /api/resources               | admin  | create a product |
| PUT    | /api/resources/:id           | admin  | update a product (partial fields allowed) |
| DELETE | /api/resources/:id           | admin  | delete a product |
| POST   | /api/orders                  | user   | checkout `{items:[{resourceId, quantity}]}` — stock is checked and deducted |
| GET    | /api/orders                  | user   | user: own orders, admin: all orders |
| GET    | /api/orders/:id              | user   | order details |
| POST   | /api/orders/:id/cancel       | user   | cancel a Pending order (stock is restored) |
| PATCH  | /api/orders/:id/status       | admin  | `{status}`: Pending → Processing → Completed, or Cancelled |
| GET    | /api/stats                   | admin  | dashboard summary |

## Connecting the Flutter app

The app automatically uses:
- `http://10.0.2.2:3000/api` on the Android emulator
- `http://localhost:3000/api` on web / desktop / iOS simulator

For a physical phone, run it with your computer's IP:

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:3000/api
```
