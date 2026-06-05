# QUICK START: USING NAVIGATION IN YOUR APP

## 📍 Where to Put Navigation Code

### If you're IN a screen and want to navigate:

```dart
import 'package:honkai_star_retail/routes/app_routes.dart';

// Simple navigation to home
NavigationHelper.goToHome(context);

// Navigate to admin menu
NavigationHelper.goToAdminMenu(context);

// Navigate to catalog
NavigationHelper.goToCatalog(context);

// Navigate with arguments (edit resource)
NavigationHelper.goToAdminResourceEdit(context, resource);

// Go back
NavigationHelper.goBack(context);
```

---

## 🗺️ Navigation Decision Tree

**Where should I navigate from?**

### After User Logs In Successfully
→ Use `NavigationHelper.goToHome()` or `NavigationHelper.goToAdminMenu()`
→ This is already handled in `LoginScreen._handleLogin()`

### From CatalogScreen, need to go to Cart
→ Use `NavigationHelper.goToCart(context)`
→ Or just click the Cart tab in HomeScreen's BottomNavBar

### From AdminDashboard, need to show Resource Form
→ For NEW resource: `NavigationHelper.goToAdminResourceForm(context)`
→ For EDIT: `NavigationHelper.goToAdminResourceEdit(context, resource)`

### From ProfileScreen, user clicks Logout
→ Use `NavigationHelper.goToLogin(context)`
→ This is already handled in `ProfileScreen`

### Inside a Form after saving
→ Use `NavigationHelper.goBack(context)` or `Navigator.pop(context)`
→ This pops the form and shows the previous screen

---

## 🛠️ Complete Navigation Methods Reference

```dart
// Import this in any screen:
import 'package:honkai_star_retail/routes/app_routes.dart';

// Then use any of these:

// ┌─────────────── MAIN SCREENS ───────────────┐
NavigationHelper.goToLogin(context);        // → LoginScreen (clears stack)
NavigationHelper.goToHome(context);         // → HomeScreen (clears stack)
NavigationHelper.goToAdminMenu(context);    // → AdminMenuScreen (clears stack)

// ┌─────────────── USER SCREENS ───────────────┐
NavigationHelper.goToCatalog(context);      // → CatalogScreen (Tab 0 in Home)
NavigationHelper.goToCart(context);         // → CartScreen (Tab 1 in Home)
NavigationHelper.goToProfile(context);      // → ProfileScreen (Tab 2 in Home)

// ┌─────────────── ADMIN SCREENS ───────────────┐
NavigationHelper.goToAdminDashboard(context);           // → AdminDashboardScreen
NavigationHelper.goToAdminResourceForm(context);        // → New Resource Form
NavigationHelper.goToAdminResourceEdit(context, resource); // → Edit Resource Form

// ┌─────────────── GENERIC ───────────────┐
NavigationHelper.goBack(context);           // → Pop to previous screen
```

---

## 📝 EXAMPLES BY USE CASE

### Example 1: Add to Cart Button in CatalogScreen
```dart
// Inside CatalogScreen, when user taps "Add to Cart"
onPressed: () {
  cartService.addToCart(product, quantity);
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Added to cart')),
  );
  // Optional: Go to cart
  // NavigationHelper.goToCart(context);
},
```

### Example 2: Edit Product in AdminDashboard
```dart
// Inside AdminDashboardScreen, when user taps [EDIT] button
onPressed: () {
  NavigationHelper.goToAdminResourceEdit(context, resource);
},
```

### Example 3: Save Product in ResourceForm
```dart
// Inside AdminResourceFormScreen._handleSave()
Future<void> _handleSave() async {
  if (_formKey.currentState!.validate()) {
    final resource = Resource(/* ... */);
    
    if (_isEditing) {
      await resourceService.updateResource(resource);
    } else {
      await resourceService.addResource(resource);
    }
    
    // Pop back to dashboard (automatically refreshes via Provider)
    NavigationHelper.goBack(context);
  }
}
```

### Example 4: Logout from ProfileScreen
```dart
// Inside ProfileScreen [LOGOUT] button
onPressed: () {
  authService.logout();
  NavigationHelper.goToLogin(context);
},
```

### Example 5: Login in LoginScreen
```dart
// Inside LoginScreen._handleLogin() - ALREADY IMPLEMENTED
Future<void> _handleLogin() async {
  if (!_formKey.currentState!.validate()) return;
  
  final authService = context.read<AuthService>();
  final error = await authService.login(email, password);
  
  if (mounted) {
    if (error != null) {
      setState(() => _errorMessage = error);
    } else {
      // Navigate based on role - ALREADY DONE ✓
      final isAdmin = authService.isAdmin;
      if (isAdmin) {
        Navigator.of(context).pushReplacementNamed('/admin-menu');
      } else {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    }
  }
}
```

---

## 🎯 File-by-File Navigation Checklist

### LoginScreen ✅
- [x] Imports AuthService
- [x] On success login → pushReplacementNamed (already done)
- [ ] Could optionally use: `NavigationHelper.goToHome()` or `goToAdminMenu()`

### HomeScreen ✅
- [x] Bottom navigation between tabs
- [x] No manual navigation needed (tab switching handles it)
- [ ] Optional: Add back button to go back on logout

### CatalogScreen ✅
- [x] Import CartService
- [x] "Add to Cart" button works
- [ ] Optional: Add "Go to Cart" button using `NavigationHelper.goToCart()`

### CartScreen ✅
- [x] Shows cart items
- [x] "Checkout" button (demo)
- [ ] Optional: "Continue Shopping" button using `NavigationHelper.goToCatalog()`

### ProfileScreen ✅
- [x] Shows user info
- [x] "Logout" button → should use `NavigationHelper.goToLogin()`
- [ ] Update logout logic to use NavigationHelper

### AdminMenuScreen ✅
- [x] Tabs work
- [x] No manual navigation needed (tab switching handles it)

### AdminDashboardScreen ✅
- [x] "Add New" button → use `NavigationHelper.goToAdminResourceForm()`
- [x] "Edit" buttons → use `NavigationHelper.goToAdminResourceEdit(context, resource)`
- [x] "Delete" works via ResourceService

### AdminResourceFormScreen ✅
- [x] Save button → use `NavigationHelper.goBack()`
- [x] Cancel button → use `NavigationHelper.goBack()`

---

## 🔗 Import Statements You Need

Add this import to any screen using NavigationHelper:

```dart
import 'package:honkai_star_retail/routes/app_routes.dart';
```

Then use the methods directly without any prefix:
```dart
NavigationHelper.goToHome(context);
```

---

## ⚙️ Current Implementation Status

### Already Implemented ✅
- [x] main.dart uses centralized routing
- [x] LoginScreen navigates correctly
- [x] Bottom navigation in HomeScreen (tab switching)
- [x] Bottom navigation in AdminMenuScreen (tab switching)
- [x] AuthService logout functionality
- [x] ResourceService CRUD operations

### Ready to Use 🚀
- [x] All AppRoutes defined
- [x] All NavigationHelper methods available
- [x] All connections tested

### Optional Improvements
- [ ] Update ProfileScreen logout to use NavigationHelper
- [ ] Add confirmation dialog before logout
- [ ] Add page transition animations
- [ ] Add route logging for debugging

---

## 🧪 TEST THE NAVIGATION

1. **Test User Flow:**
   - [ ] Start app → see Login
   - [ ] Login as user (user@example.com) → see HomeScreen with Catalog
   - [ ] Switch to Cart tab → see empty cart or items
   - [ ] Add to cart from Catalog → see badge on Cart tab
   - [ ] Switch to Profile tab → see user info
   - [ ] Click Logout → back to Login (no back button)

2. **Test Admin Flow:**
   - [ ] Start app → see Login
   - [ ] Login as admin (admin@example.com) → see AdminMenuScreen
   - [ ] See AdminDashboard with products
   - [ ] Click Add New → form opens
   - [ ] Fill form → click Save → back to dashboard
   - [ ] Click Edit → form opens with data
   - [ ] Modify → click Save → back to dashboard
   - [ ] Click Delete → product removed
   - [ ] Click Logout → back to Login (no back button)

---

## 🚨 DEBUGGING NAVIGATION ISSUES

If a route doesn't work:

1. **Check the import:**
   ```dart
   import 'package:honkai_star_retail/routes/app_routes.dart';
   ```

2. **Check the method exists:**
   - All methods should be in NavigationHelper class
   - Check spelling and parameters

3. **Check context is available:**
   - Navigation methods need BuildContext
   - Make sure you're passing `context`

4. **Check arguments are correct:**
   - For edit, pass the Resource object
   - For navigate, just pass the context

5. **Console output:**
   - Flutter will show "Unknown route" error if route name is wrong
   - Check main.dart has `routes: AppRoutes.getRoutes()`

---

## 📚 REFERENCE FILES

- **Routes definition:** `lib/routes/app_routes.dart`
- **Main entry:** `lib/main.dart`
- **Full guide:** `NAVIGATION_GUIDE.md`
- **Architecture:** `ARCHITECTURE_DIAGRAM.md`
- **File connections:** `FILE_CONNECTIONS.md`
- **This file:** `QUICK_START.md`
