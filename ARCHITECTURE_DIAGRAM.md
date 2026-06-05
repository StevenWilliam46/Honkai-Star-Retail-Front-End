# HONKAI STAR RETAIL - NAVIGATION ARCHITECTURE DIAGRAM

## Complete App Flow Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                           APP ENTRY POINT                            │
│                           lib/main.dart                              │
│  • MultiProvider (AuthService, ResourceService, CartService)        │
│  • Checks authentication state                                       │
└─────────────────────────────────────────────────────────────────────┘
                                   │
                                   ↓
                    ┌──────────────────────────────┐
                    │   Centralized Routing       │
                    │   lib/routes/app_routes.dart│
                    │                             │
                    │   AppRoutes class:          │
                    │   • Route definitions       │
                    │   • NavigationHelper        │
                    └──────────────────────────────┘
                                   │
                    ┌──────────────┴──────────────┐
                    │                              │
                    ↓                              ↓
         ┌─────────────────────┐       ┌──────────────────────┐
         │  NOT AUTHENTICATED  │       │   AUTHENTICATED      │
         └─────────────────────┘       └──────────────────────┘
                    │                              │
                    ↓                              ↓
         ┌─────────────────────┐       ┌──────────────────────┐
         │   LOGIN SCREEN      │       │    isAdmin? Check    │
         │  /login             │       │                      │
         │                     │       └──────────────────────┘
         │ • Email input       │                  │
         │ • Password input    │        ┌─────────┴──────────┐
         │ • Validate & Login  │        │                    │
         │                     │        ↓                    ↓
         └─────────────────────┘   ┌─────────────────┐  ┌──────────────────┐
                    │              │ isAdmin = true  │  │ isAdmin = false  │
             Success │              └─────────────────┘  └──────────────────┘
                    ↓                    │                      │
         ┌─────────────────────┐        ↓                       ↓
         │ Determine Role      │   ┌─────────────────┐   ┌────────────────┐
         │ Set CurrentUser     │   │  ADMIN FLOW     │   │  USER FLOW     │
         │ Update isAdmin      │   │                 │   │                │
         └─────────────────────┘   └─────────────────┘   └────────────────┘
                                            │                    │
                                            ↓                    ↓
                                   ┌─────────────────────────┐  ┌──────────────────────────┐
                                   │ ADMIN MENU SCREEN       │  │ HOME SCREEN              │
                                   │ /admin-menu             │  │ /home                    │
                                   │                         │  │ (Bottom Tab Navigation)  │
                                   │ Bottom Tabs:            │  │                          │
                                   │  Tab 0: Dashboard ←────┼→ │ Tab 0: CatalogScreen     │
                                   │  Tab 1: Statistics      │  │ Tab 1: CartScreen        │
                                   └─────────────────────────┘  │ Tab 2: ProfileScreen     │
                                            │                    └──────────────────────────┘
                                            ↓                              │
                                   ┌─────────────────────────┐              ├─────────┬──────────┐
                                   │ ADMIN DASHBOARD         │              │         │          │
                                   │ /admin-dashboard        │              ↓         ↓          ↓
                                   │                         │        ┌──────────────┐ ┌─────────────┐
                                   │ • Product list          │        │ CatalogScreen│ │ CartScreen  │
                                   │ • Search bar            │        │              │ │             │
                                   │ • [ADD NEW]────────┐    │        │ • Products   │ │ • Cart items│
                                   │ • [EDIT] per item───┼───┼────┐   │ • Filters    │ │ • Qty input │
                                   │ • [DELETE] per item │    │    │   │ • [Add Cart] │ │ • Checkout  │
                                   └─────────────────────┘    │    │   └──────────────┘ └─────────────┘
                                            │                 │    │         │              │
                                            └─────────────────┘    │         └──────────────┘
                                                                    │              │
                                            ┌──────────────────────┘              │
                                            ↓                                    │
                                   ┌─────────────────────────┐                  │
                                   │ RESOURCE FORM SCREEN    │                  │
                                   │ /admin-resource-form    │                  │
                                   │ /admin-resource-edit    │                  │
                                   │                         │                  │
                                   │ • Name input            │                  │
                                   │ • Description input     │                  │
                                   │ • Type dropdown         │                  │
                                   │ • Price input           │                  │
                                   │ • Stock input           │                  │
                                   │ • Image URL input       │                  │
                                   │ • [SAVE] button         │                  │
                                   │ • [CANCEL] button       │                  │
                                   └─────────────────────────┘                  │
                                            │                                    │
                                            │ [SAVE]                            │
                                            ├─────────────────────────────┐     │
                                            │                             │     │
                                            ↓                             │     │
                                 ResourceService                      ProfileScreen
                                 addResource() OR                      /profile
                                 updateResource()                      
                                            │                              │
                                            │ pop()                        │ "Logout"
                                            ↓                              │
                                   Admin Dashboard                        ↓
                                   (List updates)                  ┌──────────────────┐
                                            │                    │ Logout Button     │
                                            │                    │ • AuthService     │
                                            │                    │   .logout()       │
                                            └────────────────────┼──────────────────┘
                                                                  │
                                                                  │ goToLogin()
                                                                  ↓
                                                         ┌─────────────────┐
                                                         │  LOGIN SCREEN   │
                                                         │ /login          │
                                                         │                 │
                                                         │ (Stack cleared) │
                                                         │ No back button  │
                                                         └─────────────────┘


═══════════════════════════════════════════════════════════════════════════


                    SERVICES STATE MANAGEMENT

┌────────────────────────────────────────────────────────────────────┐
│                      PROVIDER SERVICES                             │
│ (Watched by UI via Consumer/context.watch)                         │
├────────────────────────────────────────────────────────────────────┤
│                                                                    │
│  AuthService                 ResourceService        CartService   │
│  ─────────────────           ─────────────────      ─────────────  │
│                                                                    │
│  • currentUser               • _resources list      • _items list  │
│  • isAuthenticated           • getResources()       • addToCart()  │
│  • isAdmin                   • addResource()        • removeFromCart
│  • login()                   • updateResource()     • updateQty()  │
│  • logout()                  • deleteResource()     • clearCart()  │
│  • register()                                       • total        │
│                                                     • itemCount    │
│ Used in:                    Used in:               Used in:        │
│ • LoginScreen               • CatalogScreen        • HomeScreen    │
│ • HomeScreen                • AdminDashboard       • CatalogScreen │
│ • ProfileScreen             • AdminResourceForm    • CartScreen    │
│ • AdminMenuScreen                                                  │
│                                                                    │
└────────────────────────────────────────────────────────────────────┘


═══════════════════════════════════════════════════════════════════════════


                    NAVIGATION HELPER METHODS

NavigationHelper class provides:

1. goToLogin(context)           → Clear stack, go to login
2. goToHome(context)            → Clear stack, go to home
3. goToAdminMenu(context)       → Clear stack, go to admin
4. goToCatalog(context)         → Push catalog
5. goToCart(context)            → Push cart
6. goToProfile(context)         → Push profile
7. goToAdminDashboard(context)  → Push admin dashboard
8. goToAdminResourceForm(ctx)   → Push new resource form
9. goToAdminResourceEdit(ctx, resource) → Push edit form with data
10. goBack(context)             → Pop to previous screen


═══════════════════════════════════════════════════════════════════════════


                    ROUTE DEFINITIONS

AppRoutes class defines all routes:

Authentication:
  • /login            → LoginScreen()

User Routes:
  • /home             → HomeScreen() + Bottom Nav
  • /catalog          → CatalogScreen() [Inside HomeScreen Tab 0]
  • /cart             → CartScreen() [Inside HomeScreen Tab 1]
  • /profile          → ProfileScreen() [Inside HomeScreen Tab 2]

Admin Routes:
  • /admin-menu       → AdminMenuScreen() + Tabs
  • /admin-dashboard  → AdminDashboardScreen() [Inside AdminMenuScreen]
  • /admin-resource-form      → AdminResourceFormScreen(null)
  • /admin-resource-edit      → AdminResourceFormScreen(Resource?)


═══════════════════════════════════════════════════════════════════════════


                    AUTHENTICATION FLOW

1. App starts → Checks AuthService.isAuthenticated
   ├─ false → Show LoginScreen
   └─ true → Check isAdmin
      ├─ true → Show AdminMenuScreen
      └─ false → Show HomeScreen

2. User clicks "Login"
   ├─ Validate credentials
   ├─ Call AuthService.login()
   └─ If success:
      ├─ Check isAdmin flag
      ├─ If admin → NavigationHelper.goToAdminMenu()
      └─ If user → NavigationHelper.goToHome()

3. User clicks "Logout" (from ProfileScreen or Admin)
   ├─ Call AuthService.logout()
   └─ Automatically triggers navigation to LoginScreen

4. Session maintained by Provider
   └─ Survives hot reload (in development)


═══════════════════════════════════════════════════════════════════════════
```

---

## 🔑 KEY CONNECTION POINTS

### Routes File → Screens
```
app_routes.dart getRoutes() returns Map<String, WidgetBuilder>
│
├─ '/login'               → LoginScreen()
├─ '/home'                → HomeScreen()
├─ '/catalog'             → CatalogScreen()
├─ '/cart'                → CartScreen()
├─ '/profile'             → ProfileScreen()
├─ '/admin-menu'          → AdminMenuScreen()
├─ '/admin-dashboard'     → AdminDashboardScreen()
├─ '/admin-resource-form' → AdminResourceFormScreen()
└─ '/admin-resource-edit' → AdminResourceFormScreen(resource)
```

### Screens → Services
```
AuthService: Used in LoginScreen, ProfileScreen, HomeScreen, AdminMenuScreen
ResourceService: Used in CatalogScreen, AdminDashboardScreen, AdminResourceForm
CartService: Used in CatalogScreen, CartScreen, HomeScreen (badge count)
```

### Services → Models
```
AuthService manages: User model
ResourceService manages: Resource model, ResourceType enum
CartService manages: CartItem model (contains Resource)
```

---

## ✅ IMPLEMENTATION STATUS

- [x] Created `lib/routes/app_routes.dart` with AppRoutes class
- [x] Created `lib/routes/app_routes.dart` with NavigationHelper class
- [x] Updated `lib/main.dart` to use centralized routing
- [x] All routes defined and connected
- [x] Documentation complete

---

## 🚀 READY TO USE

Your app now has:
- ✅ Centralized route definitions
- ✅ Navigation helper methods
- ✅ Proper state management flow
- ✅ Clear separation of concerns
- ✅ Easy to maintain and extend

Just import and use:
```dart
import 'package:honkai_star_retail/routes/app_routes.dart';

// Then use anywhere in your app:
NavigationHelper.goToHome(context);
```
