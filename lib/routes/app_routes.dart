import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/admin_menu.dart';
import '../screens/register_screen.dart';
import '../Admin/admin_Dashboard.dart';
import '../Admin/AdminResource_form.dart';
import '../models/models.dart';

/// App Routes - Central routing configuration
/// All navigation routes should be defined here for easy maintenance

class AppRoutes {
  // Root routes
  static const String login = '/login';
  static const String home = '/home';
  static const String adminMenu = '/admin-menu';
  static const String register = '/register';

  // Home screen sub-routes
  static const String catalog = '/catalog';
  static const String cart = '/cart';
  static const String profile = '/profile';

  // Admin routes
  static const String adminDashboard = '/admin-dashboard';
  static const String adminResourceForm = '/admin-resource-form';
  static const String adminResourceEdit = '/admin-resource-edit';

  /// Generate all routes for MaterialApp
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => const LoginScreen(),
      home: (context) => const HomeScreen(),
      catalog: (context) => const CatalogScreen(),
      cart: (context) => const CartScreen(),
      profile: (context) => const ProfileScreen(),
      adminMenu: (context) => const AdminMenuScreen(),
      register: (context) => const RegisterScreen(),
      adminDashboard: (context) => const AdminDashboardScreen(),
      adminResourceForm: (context) => const AdminResourceFormScreen(),
    };
  }

  /// Generate route with arguments for admin resource edit
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case adminResourceEdit:
        final resource = settings.arguments as Resource?;
        return MaterialPageRoute(
          builder: (context) => AdminResourceFormScreen(resource: resource),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (context) =>
              const Scaffold(body: Center(child: Text('Route not found'))),
        );
    }
  }
}

/// Navigation Helper - Methods for common navigation tasks
class NavigationHelper {
  /// Navigate to login screen (clears navigation stack)
  static void goToLogin(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  /// Navigate to home screen (clears navigation stack)
  static void goToHome(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
  }

  /// Navigate to admin menu (clears navigation stack)
  static void goToAdminMenu(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.adminMenu, (route) => false);
  }

  /// Navigate to register screen
  static void goToRegister(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.register);
  }

  /// Navigate to catalog
  static void goToCatalog(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.catalog);
  }

  /// Navigate to cart
  static void goToCart(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.cart);
  }

  /// Navigate to profile
  static void goToProfile(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.profile);
  }

  /// Navigate to admin dashboard
  static void goToAdminDashboard(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.adminDashboard);
  }

  /// Navigate to admin resource form (create new)
  static void goToAdminResourceForm(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.adminResourceForm);
  }

  /// Navigate to admin resource edit
  static void goToAdminResourceEdit(BuildContext context, Resource resource) {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.adminResourceEdit, arguments: resource);
  }

  /// Go back to previous screen
  static void goBack(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}
