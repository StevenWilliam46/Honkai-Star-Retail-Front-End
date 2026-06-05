# 🗺️ HONKAI STAR RETAIL - COMPLETE NAVIGATION FLOW

## 📱 App Architecture Overview

```
User Authentication (AuthService)
        ↓
  [Login Screen]
    ├─ Admin Login → [Admin Menu] → [Admin Dashboard] → [Resource Form]
    └─ User Login → [Home Screen] (Bottom Tab Navigation)
        ├─ Catalog Screen
        ├─ Cart Screen
        └─ Profile Screen
```

---

## 🔐 AUTHENTICATION FLOW

### Initial State
- App starts at `main()` with MultiProvider setup (AuthService, ResourceService, CartService)
- Consumer checks `authService.isAuthenticated` in `MyApp.home`

### Authentication Routes
```
┌─────────────────────────────────────────┐
│  [LOGIN SCREEN]                         │
│  - Email & Password Input               │
│  - Validates credentials                │
│  - Routes based on user role            │
└─────────────────────────────────────────┘
        ↓                       ↓
   [ADMIN] isAdmin=true    [USER] isAdmin=false
        ↓                       ↓
   Navigate to              Navigate to
   /admin-menu              /home
```

---

## 👥 USER FLOW (Regular User)

### Home Screen (Bottom Navigation)
The main container with 3 tabs:

```
[HOME SCREEN] - TabBar Navigation
├── Tab 0: [CATALOG SCREEN] ✓ Selected by default
│   ├─ Displays all products/resources
│   ├─ Filter by type (Light Cone, Relic, Material)
│   └─ "Add to Cart" → Calls CartService.addToCart()
│
├── Tab 1: [CART SCREEN]
│   ├─ Shows all items in cart
│   ├─ Modify quantities
│   ├─ "Checkout" button (demo mode)
│   └─ Empty state if cart is empty
│
└── Tab 2: [PROFILE SCREEN]
    ├─ Shows current user info (name, email)
    ├─ "Logout" button
    │  └─ Calls AuthService.logout()
    │     └─ Navigates to /login with stack clear
    └─ User avatar & details
```

### Navigation Paths for Users
```
1. Catalog → Cart (Via BottomNavBar Tab 1)
2. Cart → Profile (Via BottomNavBar Tab 2)
3. Profile → Logout → Login (Via pushReplacementNamed)
4. Any Tab → Logout (AuthService trigger)
```

---

## 🔧 ADMIN FLOW

### Admin Menu (Main Container)
```
[ADMIN MENU SCREEN] - Tabbed Navigation
├── Tab 0: [ADMIN DASHBOARD]
│   ├─ Search bar for resources
│   ├─ List of all products
│   ├─ [ADD NEW] button
│   │   └─ Navigate to /admin-resource-form (no argument)
│   ├─ Each item shows [EDIT] & [DELETE] buttons
│   │   ├─ [EDIT] → Navigate to /admin-resource-edit with Resource object
│   │   │   └─ Opens AdminResourceFormScreen(resource: selectedResource)
│   │   └─ [DELETE] → Calls ResourceService.deleteResource(id)
│   │       └─ List updates automatically via Provider
│   │
│   └─ Create/Update/Delete → ResourceService methods
│
└── Tab 1: [STATISTICS] (Placeholder)
    └─ Currently shows "Statistics" text
```

### Admin Navigation Paths
```
1. Admin Menu (Tab 0) → Admin Dashboard
2. Dashboard [ADD NEW] → Admin Resource Form (empty)
3. Dashboard [EDIT] → Admin Resource Form (with resource data)
4. Dashboard [DELETE] → Confirm delete → Update list
5. Form [SAVE] → Go back to Dashboard → List updates
6. Admin → Logout → Login (Via AuthService trigger)
```

---

## 📋 COMPLETE ROUTE MAP

### Route Definitions in AppRoutes
```
/login                      → LoginScreen()
/home                       → HomeScreen() + BottomNav
  ├─ /catalog              → CatalogScreen() [Tab 0]
  ├─ /cart                 → CartScreen() [Tab 1]
  └─ /profile              → ProfileScreen() [Tab 2]

/admin-menu                 → AdminMenuScreen() + Tabs
  ├─ /admin-dashboard      → AdminDashboardScreen() [Tab 0]
  └─ [Statistics]          → Center Text [Tab 1]

/admin-resource-form        → AdminResourceFormScreen(resource: null)
/admin-resource-edit        → AdminResourceFormScreen(resource: Resource)
```

---

## 🔄 SERVICE INTEGRATION

### AuthService - Controls Authentication
```
Methods:
├─ login(email, password)
│  └─ Returns error string or null on success
│  └─ Sets _currentUser
│  └─ Determines isAdmin flag
│
├─ logout()
│  └─ Clears _currentUser
│  └─ Triggers navigation back to /login
│
├─ register(name, email, password)
│  └─ Creates new user (non-admin)
│  └─ Returns error string or null on success
│
└─ Properties:
   ├─ currentUser: User? (email, name, role, token)
   ├─ isAuthenticated: bool
   └─ isAdmin: bool
```

### ResourceService - Manages Products
```
Methods:
├─ getResources() → List<Resource>
├─ getResourceById(id) → Resource?
├─ addResource(resource) → Future<void>
├─ updateResource(resource) → Future<void>
├─ deleteResource(id) → Future<void>
└─ All changes notify listeners
```

### CartService - Manages Shopping Cart
```
Methods:
├─ addToCart(resource, quantity)
├─ removeFromCart(resourceId)
├─ updateQuantity(resourceId, newQuantity)
├─ clearCart()
│
Properties:
├─ items: List<CartItem>
├─ total: double (sum of all subtotals)
├─ itemCount: int
└─ All changes notify listeners
```

---

## 🔀 NAVIGATION TRIGGERS

### From Login Screen
```
User clicks [LOGIN]:
1. Validates form
2. Calls authService.login()
3. If success:
   - isAdmin? 
     ├─ YES → pushReplacementNamed('/admin-menu')
     └─ NO → pushReplacementNamed('/home')
4. If error → Show error message
```

### From Home Screen (Catalog Tab)
```
User clicks [ADD TO CART]:
1. Calls CartService.addToCart(resource, qty)
2. Shows confirmation snackbar
3. User can navigate to Cart Tab via BottomNavBar
```

### From Admin Dashboard
```
User clicks [ADD NEW]:
1. pushNamed('/admin-resource-form') with no arguments
2. Form opens empty for creating new resource

User clicks [EDIT]:
1. pushNamed('/admin-resource-edit', arguments: resource)
2. Form opens pre-filled with resource data

User clicks [DELETE]:
1. Shows confirmation dialog
2. Calls ResourceService.deleteResource(id)
3. List updates via Provider listener

User clicks [SAVE] in Form:
1. Calls ResourceService.addResource() or updateResource()
2. Form automatically pops back to Dashboard
```

### From Any Screen - Logout
```
User clicks [LOGOUT] (in Profile or Admin):
1. Calls authService.logout()
2. pushReplacementNamed('/login')
3. Clears navigation stack (no back button)
```

---

## 💡 KEY NAVIGATION PATTERNS

### 1. Push & Replace (Complete Navigation Change)
```dart
Navigator.of(context).pushReplacementNamed('/home')
// Used for: Login → Dashboard transitions
// Effect: Replaces current screen, no back button
```

### 2. Push & Remove Until (Clear Stack)
```dart
Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false)
// Used for: Logout from any screen
// Effect: Clears entire navigation stack
```

### 3. Push Named (Add to Stack)
```dart
Navigator.of(context).pushNamed('/cart')
// Used for: Tab changes, form navigation
// Effect: Can go back with back button
```

### 4. Push with Arguments
```dart
Navigator.of(context).pushNamed('/admin-resource-edit', arguments: resource)
// Used for: Passing data between screens
// Effect: AdminResourceFormScreen receives resource in constructor
```

### 5. Pop (Go Back)
```dart
Navigator.of(context).pop()
// Used for: Dismissing forms, closing dialogs
// Effect: Returns to previous screen
```

---

## 📱 STATE MANAGEMENT FLOW

```
AuthService (Global State)
├─ isAuthenticated → Determines initial route
├─ isAdmin → Routes to admin or user flow
└─ currentUser → Displays user info

ResourceService (Global State)
├─ resources list → Displayed in Catalog & Dashboard
├─ Changes notify listeners
└─ Triggers UI updates via Consumer<ResourceService>

CartService (Global State)
├─ items → Displayed in Cart Screen
├─ total & itemCount → Displayed in UI
└─ Changes notify listeners
```

---

## ✅ TESTING THE FLOW

### Test User Credentials
```
Admin Account:
- Email: admin@example.com
- Password: 123456 (any password works in demo)
- Role: admin

Regular User:
- Email: user@example.com  
- Password: 123456
- Role: user
```

### User Flow Test Path
1. ✓ Start app → See Login Screen
2. ✓ Login as user → See Home Screen with Catalog
3. ✓ Add items to cart → See badge on Cart tab
4. ✓ Go to Cart tab → See added items
5. ✓ Go to Profile tab → See user info
6. ✓ Click Logout → Go back to Login Screen
7. ✓ Clear stack (no back button possible)

### Admin Flow Test Path
1. ✓ Start app → See Login Screen
2. ✓ Login as admin → See Admin Menu
3. ✓ Click Add New → See empty Resource Form
4. ✓ Fill form → Click Save → Form pops, Dashboard updates
5. ✓ Click Edit on resource → Form pre-fills data
6. ✓ Modify → Click Save → Dashboard updates
7. ✓ Click Delete → Confirm → Resource removed
8. ✓ Click Logout → Go back to Login Screen

---

## 🐛 DEBUGGING NAVIGATION ISSUES

If a route is not working:

1. **Check AppRoutes is imported**
   ```dart
   import 'package:honkai_star_retail/routes/app_routes.dart';
   ```

2. **Verify route is in MaterialApp.routes**
   ```dart
   routes: AppRoutes.getRoutes(),
   ```

3. **Check Context availability**
   - Navigation requires BuildContext
   - Wrap navigation in WidgetsBinding.addPostFrameCallback if needed

4. **Verify arguments are passed correctly**
   ```dart
   // Sending
   Navigator.pushNamed(context, '/admin-resource-edit', arguments: resource);
   
   // Receiving in onGenerateRoute
   final resource = settings.arguments as Resource?;
   ```

5. **Check AuthService state changes**
   ```dart
   // Add listener to AuthService
   authService.addListener(() => print('Auth changed'));
   ```

---

## 📝 NEXT STEPS TO IMPLEMENT

1. ✅ Create `lib/routes/app_routes.dart` with central route definitions
2. ✅ Update `main.dart` to use `AppRoutes.getRoutes()`
3. Add error handling for undefined routes
4. Implement deep linking (if needed)
5. Add route logging for debugging
6. Test all navigation paths
