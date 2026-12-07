import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/admin/admin_dashboard.dart';
import '../screens/admin/admin_resource_form.dart';
import '../screens/admin/admin_menu.dart';
import '../screens/cart_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../services/services.dart';

/// Central routing configuration.
class AppRoutes {
  static const String login = '/login';
  static const String home = '/home';
  static const String adminMenu = '/admin-menu';
  static const String register = '/register';

  static const String catalog = '/catalog';
  static const String cart = '/cart';
  static const String profile = '/profile';

  static const String adminDashboard = '/admin-dashboard';
  static const String adminResourceForm = '/admin-resource-form';
  static const String adminResourceEdit = '/admin-resource-edit';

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

class NavigationHelper {
  /// Return to the first screen (AuthGate picks the right one).
  static void goToRoot(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  static void goToLogin(BuildContext context) => goToRoot(context);
  static void goToHome(BuildContext context) => goToRoot(context);
  static void goToAdminMenu(BuildContext context) => goToRoot(context);

  static void goToRegister(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.register);
  }

  static void goToCatalog(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.catalog);
  }

  static void goToCart(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.cart);
  }

  static void goToProfile(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.profile);
  }

  static void goToAdminDashboard(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.adminDashboard);
  }

  static void goToAdminResourceForm(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.adminResourceForm);
  }

  static void goToAdminResourceEdit(BuildContext context, Resource resource) {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.adminResourceEdit, arguments: resource);
  }

  static void goBack(BuildContext context) {
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  /// Logout: clear cart & orders, then return to the login screen.
  static void logout(BuildContext context) {
    context.read<CartService>().clearCart();
    context.read<OrderService>().clear();
    context.read<AuthService>().logout();
    goToRoot(context);
  }
}
