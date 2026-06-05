# NAVIGATION TREE - COMPLETE APP STRUCTURE

```
HONKAI STAR RETAIL APP
│
├─ AUTHENTICATION LAYER
│  │
│  ├─ LOGIN SCREEN (/login)
│  │  │
│  │  ├─ [VALID: admin@example.com]
│  │  │  └─ pushReplacementNamed('/admin-menu')
│  │  │     └─ → ADMIN FLOW
│  │  │
│  │  ├─ [VALID: user@example.com]
│  │  │  └─ pushReplacementNamed('/home')
│  │  │     └─ → USER FLOW
│  │  │
│  │  └─ [INVALID CREDENTIALS]
│  │     └─ Show error message, stay on login
│  │
│  └─ LOGOUT TRIGGER
│     └─ pushNamedAndRemoveUntil('/login', (route) => false)
│        └─ Clears navigation stack
│
│
├─ USER FLOW (/home)
│  │
│  └─ HOME SCREEN (Container with BottomNavigationBar)
│     │
│     ├─ TAB 0: CATALOG SCREEN (/catalog)
│     │  │
│     │  ├─ Display: Product list
│     │  ├─ Features:
│     │  │  ├─ Filter by type
│     │  │  ├─ Search products
│     │  │  └─ [ADD TO CART] buttons
│     │  │     └─ cartService.addToCart(resource, qty)
│     │  │
│     │  └─ Uses Services:
│     │     ├─ ResourceService (watch products)
│     │     └─ CartService (add items)
│     │
│     ├─ TAB 1: CART SCREEN (/cart)
│     │  │
│     │  ├─ Display: Items in cart
│     │  ├─ Features:
│     │  │  ├─ Modify quantities
│     │  │  ├─ Remove items
│     │  │  ├─ Show total price
│     │  │  └─ [CHECKOUT] button (demo)
│     │  │
│     │  └─ Uses Services:
│     │     └─ CartService (watch items, total)
│     │
│     └─ TAB 2: PROFILE SCREEN (/profile)
│        │
│        ├─ Display: User info
│        ├─ Features:
│        │  ├─ Show user name
│        │  ├─ Show user email
│        │  └─ [LOGOUT] button
│        │     └─ authService.logout()
│        │        └─ pushNamedAndRemoveUntil('/login')
│        │
│        └─ Uses Services:
│           └─ AuthService (show current user, logout)
│
│
├─ ADMIN FLOW (/admin-menu)
│  │
│  └─ ADMIN MENU SCREEN (Container with Tabs)
│     │
│     ├─ TAB 0: ADMIN DASHBOARD (/admin-dashboard)
│     │  │
│     │  ├─ Display: All products list
│     │  ├─ Features:
│     │  │  ├─ Search bar
│     │  │  │  └─ Filter products
│     │  │  │
│     │  │  ├─ [ADD NEW] button
│     │  │  │  └─ pushNamed('/admin-resource-form')
│     │  │  │     └─ → RESOURCE FORM SCREEN (empty)
│     │  │  │
│     │  │  ├─ Per item [EDIT] button
│     │  │  │  └─ pushNamed('/admin-resource-edit', arguments: resource)
│     │  │  │     └─ → RESOURCE FORM SCREEN (prefilled)
│     │  │  │
│     │  │  └─ Per item [DELETE] button
│     │  │     └─ resourceService.deleteResource(id)
│     │  │        └─ List refreshes via Provider
│     │  │
│     │  └─ Uses Services:
│     │     └─ ResourceService (list, add, update, delete)
│     │
│     ├─ TAB 1: STATISTICS (placeholder)
│     │  └─ Display: "Statistics" text
│     │
│     └─ Logout trigger (same as user flow)
│        └─ pushNamedAndRemoveUntil('/login')
│
│
└─ FORM SCREENS
   │
   ├─ RESOURCE FORM (CREATE) (/admin-resource-form)
   │  │
   │  ├─ Mode: CREATE (resource is null)
   │  ├─ Fields:
   │  │  ├─ Name (TextFormField)
   │  │  ├─ Description (TextFormField)
   │  │  ├─ Type (DropdownButton)
   │  │  ├─ Price (TextFormField)
   │  │  ├─ Stock (TextFormField)
   │  │  └─ Image URL (TextFormField)
   │  │
   │  ├─ Buttons:
   │  │  ├─ [SAVE]
   │  │  │  └─ resourceService.addResource(resource)
   │  │  │     └─ pop() → AdminDashboard
   │  │  │
   │  │  └─ [CANCEL]
   │  │     └─ pop() → AdminDashboard
   │  │
   │  └─ Uses Services:
   │     └─ ResourceService (add)
   │
   └─ RESOURCE FORM (EDIT) (/admin-resource-edit)
      │
      ├─ Mode: EDIT (resource is provided)
      ├─ Fields: (prefilled with resource data)
      │  ├─ Name (shows current)
      │  ├─ Description (shows current)
      │  ├─ Type (shows current)
      │  ├─ Price (shows current)
      │  ├─ Stock (shows current)
      │  └─ Image URL (shows current)
      │
      ├─ Buttons:
      │  ├─ [SAVE]
      │  │  └─ resourceService.updateResource(resource)
      │  │     └─ pop() → AdminDashboard
      │  │
      │  └─ [CANCEL]
      │     └─ pop() → AdminDashboard
      │
      └─ Uses Services:
         └─ ResourceService (update)
```

---

## 📍 STATE AT EACH LOCATION

```
LOGIN SCREEN
├─ State: Not authenticated
├─ Can navigate to: None (login first)
└─ Services available: AuthService

HOME SCREEN (User)
├─ State: Authenticated + isAdmin=false
├─ Current tabs: Catalog, Cart, Profile
├─ Can navigate to: Any tab (internal)
└─ Services available: AuthService, ResourceService, CartService

CATALOG SCREEN
├─ State: Inside HOME SCREEN
├─ Can navigate to: Cart tab (via BottomNav)
├─ Actions: Filter, Add to cart
└─ Services available: ResourceService, CartService

CART SCREEN
├─ State: Inside HOME SCREEN
├─ Can navigate to: Catalog/Profile tab (via BottomNav)
├─ Actions: Modify qty, Remove, Checkout (demo)
└─ Services available: CartService

PROFILE SCREEN
├─ State: Inside HOME SCREEN
├─ Can navigate to: Catalog/Cart tab (via BottomNav), Logout
├─ Actions: Show profile, Logout
└─ Services available: AuthService

ADMIN MENU SCREEN (Admin)
├─ State: Authenticated + isAdmin=true
├─ Current tabs: Dashboard, Statistics
├─ Can navigate to: Any tab (internal)
└─ Services available: AuthService, ResourceService

ADMIN DASHBOARD
├─ State: Inside ADMIN MENU SCREEN
├─ Can navigate to: Resource Form (new/edit), Statistics tab
├─ Actions: Search, Add, Edit, Delete
└─ Services available: ResourceService

ADMIN RESOURCE FORM (New)
├─ State: Creating new resource
├─ Can navigate to: Back to Dashboard (save/cancel)
├─ Actions: Fill form, Save, Cancel
└─ Services available: ResourceService

ADMIN RESOURCE FORM (Edit)
├─ State: Editing existing resource
├─ Can navigate to: Back to Dashboard (save/cancel)
├─ Actions: Modify form, Save, Cancel
└─ Services available: ResourceService
```

---

## 🎯 QUICK NAVIGATION LOOKUP TABLE

| From Screen | To Screen | Method | Notes |
|------------|-----------|---------|-------|
| LoginScreen | HomeScreen | `goToHome()` | After user login |
| LoginScreen | AdminMenu | `goToAdminMenu()` | After admin login |
| HomeScreen Tab 0 | HomeScreen Tab 1 | Tab switch | No code needed |
| HomeScreen Tab 1 | HomeScreen Tab 0 | Tab switch | No code needed |
| ProfileScreen | LoginScreen | `goToLogin()` | On logout |
| Any | LoginScreen | `goToLogin()` | Emergency logout |
| AdminDashboard | ResourceForm (new) | `goToAdminResourceForm()` | Create mode |
| AdminDashboard | ResourceForm (edit) | `goToAdminResourceEdit(ctx, resource)` | Edit mode |
| ResourceForm | AdminDashboard | `goBack()` | Save or cancel |
| AdminMenu Tab 0 | AdminMenu Tab 1 | Tab switch | No code needed |
| AdminMenu | LoginScreen | `goToLogin()` | On logout |

---

## 💾 DATA FLOW

```
USER LOGS IN
    ↓
AuthService.login()
    ├─ Validates credentials
    ├─ Sets _currentUser
    ├─ Sets isAdmin flag
    └─ Notifies listeners
    ↓
MultiProvider listener triggered
    ├─ Updates UI
    └─ Home/Admin shows based on isAdmin
    ↓
User interacts with app
    ├─ Add to cart → CartService.addToCart()
    ├─ Add product → ResourceService.addResource()
    ├─ Update product → ResourceService.updateResource()
    └─ Delete product → ResourceService.deleteResource()
    ↓
Services notifyListeners()
    └─ UI updates via Consumer/context.watch()
    ↓
USER LOGS OUT
    ↓
AuthService.logout()
    ├─ Clears _currentUser
    ├─ Clears isAdmin
    └─ Notifies listeners
    ↓
NavigationHelper.goToLogin()
    ├─ pushNamedAndRemoveUntil()
    └─ Clears navigation stack
    ↓
LoginScreen shown
```

---

## 🔐 SECURITY NOTES

```
Login Flow:
1. No credentials stored in app code
2. AuthService validates against dummy users
3. In production: Replace with real API calls
4. Tokens stored in service only (session-based)

Logout Flow:
1. Clear all user data from AuthService
2. Clear navigation stack
3. No back button possible after logout
4. Force user back to login screen

Admin Check:
1. isAdmin flag from User model
2. AdminMenuScreen redirects if not admin
3. Admin routes not accessible without admin flag
```

---

## ⚡ PERFORMANCE NOTES

```
Navigation Performance:
├─ Tab switching: O(1) - just state change
├─ Push named: O(1) - uses route map
├─ Pop: O(1) - simple stack operation
└─ Clear stack: O(n) - removes all routes

Provider Performance:
├─ Consumer rebuilds only affected widget
├─ ChangeNotifier batches multiple updates
├─ context.watch() only rebuilds on change
└─ Read-only (context.read) no rebuild

Data Flow:
├─ Add to cart: Updates CartService → UI rebuilds
├─ Add product: Updates ResourceService → Dashboard refreshes
├─ Delete product: Updates ResourceService → List rebuilds
└─ All changes are batched for efficiency
```

---

## 🧵 CONCURRENCY & ASYNC

```
Async Operations:
├─ AuthService.login() → Future<String?>
├─ ResourceService.addResource() → Future<void>
├─ ResourceService.updateResource() → Future<void>
└─ ResourceService.deleteResource() → Future<void>

Navigation Timing:
├─ Form save calls async service
├─ Then waits with mounted check
├─ Then navigates back
└─ Provider automatically refreshes list

Stack Behavior:
├─ pushNamed: Adds to stack
├─ pushReplacementNamed: Replaces top
├─ pushNamedAndRemoveUntil: Removes until condition
└─ pop: Returns from stack
```

---

## 🎓 LEARNING CHECKLIST

- [ ] Understand login flow
- [ ] Understand user home flow
- [ ] Understand admin flow
- [ ] Know where to use NavigationHelper
- [ ] Know which services to use in which screen
- [ ] Understand data flow with Provider
- [ ] Can navigate manually if needed
- [ ] Can add new routes
- [ ] Can debug navigation issues

---

**Navigation Tree Last Updated: 2024**
**App: Honkai Star Retail**
**Version: 1.0**
