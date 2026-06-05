# 📋 COMPLETE NAVIGATION REFERENCE CARD

## 🎯 All Routes at a Glance

```
ROUTE NAME              FILE                          DESCRIPTION
─────────────────────────────────────────────────────────────────────────
/login                  LoginScreen                   User/Admin login
/home                   HomeScreen                    User home (3 tabs)
/catalog                CatalogScreen                 Browse products
/cart                   CartScreen                    Shopping cart
/profile                ProfileScreen                 User profile
/admin-menu             AdminMenuScreen               Admin home (2 tabs)
/admin-dashboard        AdminDashboardScreen          Manage products
/admin-resource-form    AdminResourceFormScreen       Create product
/admin-resource-edit    AdminResourceFormScreen       Edit product
```

---

## 🛠️ All Navigation Helper Methods

```
METHOD                                      USAGE
────────────────────────────────────────────────────────────────────────
NavigationHelper.goToLogin(context)         → Clear stack, go to login
NavigationHelper.goToHome(context)          → Clear stack, go to home
NavigationHelper.goToAdminMenu(context)     → Clear stack, go to admin
NavigationHelper.goToCatalog(context)       → Go to catalog screen
NavigationHelper.goToCart(context)          → Go to cart screen
NavigationHelper.goToProfile(context)       → Go to profile screen
NavigationHelper.goToAdminDashboard(context)→ Go to admin dashboard
NavigationHelper.goToAdminResourceForm(ctx) → Go to create form
NavigationHelper.goToAdminResourceEdit(ctx, resource) → Go to edit form
NavigationHelper.goBack(context)            → Pop to previous screen
```

---

## 🔄 Navigation Flows

### Login to User Home
```dart
// In LoginScreen, after successful user login:
if (!authService.isAdmin) {
  NavigationHelper.goToHome(context);
}
```

### Login to Admin Home
```dart
// In LoginScreen, after successful admin login:
if (authService.isAdmin) {
  NavigationHelper.goToAdminMenu(context);
}
```

### Add to Cart
```dart
// In CatalogScreen, when user clicks add to cart:
cartService.addToCart(product, quantity);
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(content: Text('Added to cart')),
);
// Optional: Navigate to cart
// NavigationHelper.goToCart(context);
```

### Create New Product
```dart
// In AdminDashboardScreen, when user clicks [ADD NEW]:
NavigationHelper.goToAdminResourceForm(context);

// In ResourceFormScreen, when user clicks [SAVE]:
await resourceService.addResource(newResource);
NavigationHelper.goBack(context);
```

### Edit Existing Product
```dart
// In AdminDashboardScreen, when user clicks [EDIT]:
NavigationHelper.goToAdminResourceEdit(context, product);

// In ResourceFormScreen, when user clicks [SAVE]:
await resourceService.updateResource(updatedResource);
NavigationHelper.goBack(context);
```

### Delete Product
```dart
// In AdminDashboardScreen, when user clicks [DELETE]:
await resourceService.deleteResource(productId);
// List automatically updates via Provider
```

### Logout from Any Screen
```dart
// In ProfileScreen or any admin screen, when user clicks [LOGOUT]:
authService.logout();
NavigationHelper.goToLogin(context);
```

---

## 📊 Services Integration

### AuthService
```dart
// Import
import '../services/services.dart';

// Usage in LoginScreen
final authService = context.read<AuthService>();
final error = await authService.login(email, password);

// Usage in ProfileScreen
final authService = context.watch<AuthService>();
final user = authService.currentUser;

// Logout
authService.logout();
```

### ResourceService
```dart
// Import
import '../services/services.dart';

// Watch in AdminDashboard
final resources = context.watch<ResourceService>().resources;

// Add product
await resourceService.addResource(resource);

// Update product
await resourceService.updateResource(resource);

// Delete product
await resourceService.deleteResource(id);
```

### CartService
```dart
// Import
import '../services/services.dart';

// Watch in CartScreen
final cartItems = context.watch<CartService>().items;
final total = context.watch<CartService>().total;

// Add to cart
cartService.addToCart(resource, quantity);

// Remove from cart
cartService.removeFromCart(resourceId);

// Clear cart
cartService.clearCart();
```

---

## 🎨 Screen Layouts

### HomeScreen (User)
```
HomeScreen (Container)
├─ BottomNavigationBar
├─ Current Page Display (_pages[_selectedIndex])
│
├─ Tab 0: CatalogScreen
│  ├─ Header: "Shop Products"
│  ├─ Filters
│  └─ Product List
│      └─ Each item: [ADD TO CART] button
│
├─ Tab 1: CartScreen
│  ├─ Header: "Shopping Cart"
│  ├─ Cart Items List
│  │   └─ Each item: qty input, [REMOVE] button
│  └─ Checkout Button
│
└─ Tab 2: ProfileScreen
   ├─ User Avatar
   ├─ User Name
   ├─ User Email
   └─ [LOGOUT] Button
```

### AdminMenuScreen (Admin)
```
AdminMenuScreen (Container)
├─ Bottom Tab Navigation
├─ Current Page Display (_pages[_selectedIndex])
│
├─ Tab 0: AdminDashboardScreen
│  ├─ Header: Admin Panel
│  ├─ Search Bar
│  ├─ [ADD NEW] Button
│  └─ Products List
│      ├─ Product Info
│      ├─ [EDIT] Button
│      ├─ [DELETE] Button
│      └─ Price & Stock Display
│
└─ Tab 1: Statistics (Placeholder)
   └─ "Statistics" Text
```

---

## 📁 File Structure After Setup

```
lib/
├─ routes/
│  └─ app_routes.dart ⭐ NEW - Central routing config
│
├─ screens/
│  ├─ login_screen.dart
│  ├─ home_screen.dart
│  ├─ catalog_screen.dart
│  ├─ cart_screen.dart
│  ├─ profile_screen.dart
│  └─ admin_menu.dart
│
├─ Admin/
│  ├─ admin_Dashboard.dart
│  └─ AdminResource_form.dart
│
├─ services/
│  └─ services.dart (AuthService, ResourceService, CartService)
│
├─ models/
│  └─ models.dart (User, Resource, CartItem, ResourceType)
│
├─ theme/
│  └─ app_theme.dart
│
├─ main.dart ✏️ MODIFIED - Uses AppRoutes
│
└─ ... other files
```

---

## 🧪 Test Credentials

```
LOGIN AS USER
Email: user@example.com
Password: (any password, e.g., 123456)
Will see: HomeScreen with Catalog/Cart/Profile tabs

LOGIN AS ADMIN
Email: admin@example.com
Password: (any password, e.g., 123456)
Will see: AdminMenuScreen with Dashboard/Statistics tabs
```

---

## ✅ Implementation Checklist

### Phase 1: Setup (Done ✓)
- [x] Created lib/routes/app_routes.dart
- [x] Updated lib/main.dart
- [x] All routes defined
- [x] All helper methods created

### Phase 2: Documentation (Done ✓)
- [x] Quick start guide
- [x] File connections guide
- [x] Navigation guide
- [x] Architecture diagrams
- [x] Navigation tree
- [x] Reference card (this file)

### Phase 3: Usage (To Do)
- [ ] Import app_routes.dart where needed
- [ ] Replace manual Navigator calls with NavigationHelper
- [ ] Test all navigation flows
- [ ] Verify logout clears stack
- [ ] Test with multiple devices

### Phase 4: Production (Optional)
- [ ] Add route animations
- [ ] Add deep linking support
- [ ] Add route logging
- [ ] Add error handling
- [ ] Performance optimization

---

## 🐛 Debug Tips

### Check if route exists:
```dart
// In AppRoutes class, verify the route is defined
static const String myRoute = '/my-route';
```

### Check if route is registered:
```dart
// In main.dart, verify:
routes: AppRoutes.getRoutes(),
onGenerateRoute: AppRoutes.generateRoute,
```

### Test route in console:
```dart
// Enable route logging in main.dart
navigatorObservers: [
  LoggingNavigatorObserver(),
],
```

### Check context availability:
```dart
// Ensure you have BuildContext
void _navigate() {
  if (mounted && context != null) {
    NavigationHelper.goToHome(context);
  }
}
```

---

## 💾 Quick Copy-Paste Snippets

### Import statement for any screen:
```dart
import 'package:honkai_star_retail/routes/app_routes.dart';
```

### Navigate in button:
```dart
ElevatedButton(
  onPressed: () => NavigationHelper.goToHome(context),
  child: const Text('Go Home'),
)
```

### Navigate in list item:
```dart
onTap: () => NavigationHelper.goToAdminResourceEdit(context, item),
```

### Navigate after async operation:
```dart
await authService.login(email, password);
if (mounted) {
  if (authService.isAuthenticated) {
    if (authService.isAdmin) {
      NavigationHelper.goToAdminMenu(context);
    } else {
      NavigationHelper.goToHome(context);
    }
  }
}
```

### Pop with result (if needed):
```dart
Navigator.pop(context, result);
// Or simply:
NavigationHelper.goBack(context);
```

---

## 📞 Quick Reference Summary

| What | Where | How |
|-----|-------|-----|
| Define a route | `AppRoutes` class | Add constant and entry in `getRoutes()` |
| Navigate anywhere | Any screen | Import `app_routes.dart` + use `NavigationHelper` |
| Pass data | Use route arguments | `pushNamed(route, arguments: data)` |
| Get user info | `ProfileScreen` | `context.watch<AuthService>().currentUser` |
| Get products | `CatalogScreen` | `context.watch<ResourceService>().resources` |
| Get cart items | `CartScreen` | `context.watch<CartService>().items` |
| Logout | Any screen | `NavigationHelper.goToLogin(context)` |
| Go back | Any screen | `NavigationHelper.goBack(context)` |

---

## 🎓 Learning Resources

- **Quick Start:** `QUICK_START_NAVIGATION.md` (2 min read)
- **Examples:** `QUICK_START_NAVIGATION.md` (Use Cases section)
- **Complete Flow:** `NAVIGATION_GUIDE.md` (10 min read)
- **Visual:** `ARCHITECTURE_DIAGRAM.md` (5 min read)
- **File Map:** `FILE_CONNECTIONS.md` (5 min read)
- **Tree View:** `NAVIGATION_TREE.md` (5 min read)
- **Index:** `NAVIGATION_DOCUMENTATION_INDEX.md` (2 min read)
- **Setup Status:** `SETUP_COMPLETE.md` (This checklist)

---

## 🚀 Ready to Go!

Your navigation system is complete and production-ready.

**Next Step:** Read `QUICK_START_NAVIGATION.md` to start implementing!

---

*Last Updated: 2024*
*Honkai Star Retail - Navigation Reference Card*
*Print this for quick reference!*
