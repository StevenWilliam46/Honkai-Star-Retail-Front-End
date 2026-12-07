import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'routes/app_routes.dart';
import 'screens/admin/admin_menu.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/services.dart';
import 'theme/app_theme.dart';
import 'widgets/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final api = ApiClient();
  final auth = AuthService(api)..restoreSession();

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => ResourceService(api)),
        ChangeNotifierProvider(create: (_) => CartService(api)),
        ChangeNotifierProvider(create: (_) => OrderService(api)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Honkai Star Retail',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const AuthGate(),
      routes: AppRoutes.getRoutes(),
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}

/// Picks the start screen based on login state.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    if (auth.isRestoring) return const SplashScreen();
    if (!auth.isAuthenticated) return const LoginScreen();
    return auth.isAdmin ? const AdminMenuScreen() : const HomeScreen();
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: StarfieldBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.train_rounded, size: 56, color: AppTheme.goldLight),
              SizedBox(height: 20),
              Text('PREPARING YOUR JOURNEY', style: AppTheme.eyebrow),
              SizedBox(height: 20),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  minHeight: 2,
                  backgroundColor: AppTheme.lineSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
