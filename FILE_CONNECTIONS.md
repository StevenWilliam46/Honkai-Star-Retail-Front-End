# 📁 FILE CONNECTION REFERENCE

## Directory Structure with Navigation Links

```
lib/
│
├── main.dart ⭐ ENTRY POINT
│   └─ Sets up MultiProvider (AuthService, ResourceService, CartService)
│   └─ Uses AppRoutes for centralized routing
│   └─ Routes to LoginScreen or Home/Admin based on auth state
│
├── routes/
│   └── app_routes.dart ⭐ CENTRALIZED ROUTING CONFIG
│       └─ Defines all route paths (AppRoutes class)
│       └─ Provides navigation helper methods
│       └─ Handles route generation with arguments
│
├── services/
│   └── services.dart
│       ├── AuthService (manages login/logout, user role)
│       │   └─ Triggers navigation on login/logout
│       ├── ResourceService (manages product list)
│       │   └─ Used in: CatalogScreen, AdminDashboardScreen
│       └── CartService (manages shopping cart)
│           └─ Used in: CatalogScreen, CartScreen, HomeScreen
│
├── theme/
│   └── app_theme.dart (UI styling - referenced in all screens)
│
├── models/
│   └── models.dart
│       ├── User (id, name, email, role)
│       ├── Resource (id, name, type, price, stock)
│       ├── CartItem (resource + quantity)
│       └── ResourceType constants
│
├── screens/
│   ├── login_screen.dart 🔐 LOGIN FLOW
│   │   ├─ Input: email, password
│   │   ├─ Uses: AuthService
│   │   ├─ On Success:
│   │   │   ├─ Admin → pushReplacementNamed('/admin-menu')
│   │   │   └─ User → pushReplacementNamed('/home')
│   │   └─ On Error: Show error message
│   │
│   ├── home_screen.dart 🏠 USER HOME (Bottom Tab Navigation)
│   │   ├─ Tab 0 → CatalogScreen (Default)
│   │   ├─ Tab 1 → CartScreen
│   │   ├─ Tab 2 → ProfileScreen
│   │   └─ Uses: CartService (watches item count), AuthService
│   │
│   ├── catalog_screen.dart 🛍️ PRODUCT LISTING
│   │   ├─ Displays products from ResourceService
│   │   ├─ Filter by type
│   │   ├─ "Add to Cart" button
│   │   │   └─ Calls CartService.addToCart()
│   │   └─ Uses: ResourceService, CartService
│   │
│   ├── cart_screen.dart 🛒 SHOPPING CART
│   │   ├─ Shows CartService.items
│   │   ├─ Modify quantities
│   │   ├─ "Checkout" button (demo)
│   │   └─ Uses: CartService
│   │
│   ├── profile_screen.dart 👤 USER PROFILE
│   │   ├─ Shows AuthService.currentUser info
│   │   ├─ "Logout" button
│   │   │   └─ Calls AuthService.logout()
│   │   │       └─ Triggers pushNamedAndRemoveUntil('/login')
│   │   └─ Uses: AuthService
│   │
│   └── admin_menu.dart 🔧 ADMIN HOME (Tab Navigation)
│       ├─ Tab 0 → AdminDashboardScreen
│       ├─ Tab 1 → Statistics (Placeholder)
│       └─ Uses: AuthService (checks isAdmin)
│
└── Admin/
    ├── admin_Dashboard.dart 📊 ADMIN DASHBOARD
    │   ├─ Lists all resources
    │   ├─ Search functionality
    │   ├─ [ADD NEW] button
    │   │   └─ pushNamed('/admin-resource-form')
    │   ├─ [EDIT] button per item
    │   │   └─ pushNamed('/admin-resource-edit', arguments: resource)
    │   ├─ [DELETE] button per item
    │   │   └─ Calls ResourceService.deleteResource()
    │   └─ Uses: ResourceService
    │
    └── AdminResource_form.dart 📝 RESOURCE FORM
        ├─ Can create new or edit existing
        ├─ Receives Resource? from arguments
        ├─ Form fields: name, description, type, price, stock, image
        ├─ [SAVE] button
        │   ├─ Validates form
        │   ├─ Calls ResourceService.addResource() or updateResource()
        │   └─ pop() back to AdminDashboardScreen
        └─ Uses: ResourceService
```

---

## 🔗 NAVIGATION CONNECTION FLOW

### 1️⃣ AUTHENTICATION → HOME

```
main.dart (checks AuthService.isAuthenticated)
    ↓
LoginScreen (user enters credentials)
    ├─ AuthService.login() succeeds
    ├─ isAdmin? 
    │   ├─ YES → NavigationHelper.goToAdminMenu()
    │   │         ↓
    │   │    AdminMenuScreen
    │   │
    │   └─ NO → NavigationHelper.goToHome()
    │           ↓
    │      HomeScreen (shows 3 tabs)
    │
    └─ AuthService.login() fails
        ↓
    Show error message, stay on LoginScreen
```

### 2️⃣ USER NAVIGATION (HomeScreen Tabs)

```
HomeScreen (Container with bottom navigation)
    ├─ CatalogScreen (Tab 0 - Default)
    │   └─ Add to Cart → CartService.addToCart()
    │
    ├─ CartScreen (Tab 1)
    │   └─ Shows CartService.items
    │
    └─ ProfileScreen (Tab 2)
        ├─ Show user info from AuthService.currentUser
        └─ Logout → NavigationHelper.goToLogin()
```

### 3️⃣ ADMIN NAVIGATION

```
AdminMenuScreen (Container with tabs)
    ├─ AdminDashboardScreen (Tab 0 - Default)
    │   ├─ [ADD NEW] → pushNamed('/admin-resource-form')
    │   │                ↓
    │   │            AdminResourceFormScreen(resource: null)
    │   │                ↓ [SAVE]
    │   │            ResourceService.addResource()
    │   │                ↓ pop()
    │   │            AdminDashboardScreen (refreshed)
    │   │
    │   ├─ [EDIT] button → pushNamed('/admin-resource-edit', arguments: resource)
    │   │                    ↓
    │   │            AdminResourceFormScreen(resource: selected)
    │   │                ↓ [SAVE]
    │   │            ResourceService.updateResource()
    │   │                ↓ pop()
    │   │            AdminDashboardScreen (refreshed)
    │   │
    │   └─ [DELETE] button → ResourceService.deleteResource()
    │                         ↓
    │                   AdminDashboardScreen (refreshed)
    │
    └─ Statistics (Tab 1 - Placeholder)
```

### 4️⃣ LOGOUT FROM ANY SCREEN

```
Any Screen with Logout button
    ↓
AuthService.logout()
    ↓
NavigationHelper.goToLogin()
    └─ pushNamedAndRemoveUntil('/login', (route) => false)
        ↓
    LoginScreen (cleared stack, no back button)
```

---

## 🎯 WHICH SERVICE EACH SCREEN USES

| Screen | AuthService | ResourceService | CartService |
|--------|------------|-----------------|------------|
| LoginScreen | ✅ (login) | ❌ | ❌ |
| HomeScreen | ✅ (watch) | ❌ | ✅ (watch items) |
| CatalogScreen | ❌ | ✅ (watch resources) | ✅ (addToCart) |
| CartScreen | ❌ | ❌ | ✅ (watch items, total) |
| ProfileScreen | ✅ (show user, logout) | ❌ | ❌ |
| AdminMenuScreen | ✅ (check isAdmin) | ❌ | ❌ |
| AdminDashboardScreen | ❌ | ✅ (watch, add, update, delete) | ❌ |
| AdminResourceFormScreen | ❌ | ✅ (add/update) | ❌ |

---

## 🚀 QUICK IMPLEMENTATION CHECKLIST

- [✅] Created `lib/routes/app_routes.dart` with centralized routing
- [✅] Updated `lib/main.dart` to use `AppRoutes.getRoutes()`
- [✅] All navigation paths defined in `AppRoutes` class
- [ ] Import `NavigationHelper` in screens that need custom navigation
- [ ] Test all routes with the provided test credentials

### Example Usage in Your Screens

**Before:**
```dart
Navigator.of(context).pushReplacementNamed('/home');
```

**After (with helper):**
```dart
import 'package:honkai_star_retail/routes/app_routes.dart';

NavigationHelper.goToHome(context);
// Or for advanced usage:
NavigationHelper.goToAdminResourceEdit(context, selectedResource);
```

---

## 📱 Test Credentials

```
Admin:
- Email: admin@example.com
- Password: (any password, e.g., 123456)

User:
- Email: user@example.com
- Password: (any password, e.g., 123456)
```

---

## 🐛 If Navigation Isn't Working

1. **Verify AppRoutes.dart exists** in `lib/routes/app_routes.dart`
2. **Check main.dart imports** the new app_routes.dart
3. **Verify route names match exactly** (case-sensitive)
4. **Check context is available** in navigation calls
5. **Look at console output** for route errors
6. **Test with test credentials** above

---

## 💡 Additional Resources

- Full navigation documentation: `NAVIGATION_GUIDE.md`
- Route definitions: `lib/routes/app_routes.dart`
- Entry point: `lib/main.dart`
- Services: `lib/services/services.dart`
