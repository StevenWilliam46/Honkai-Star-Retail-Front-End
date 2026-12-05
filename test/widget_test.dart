import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:honkai_star_retail/main.dart';
import 'package:honkai_star_retail/services/services.dart';
import 'package:honkai_star_retail/theme/app_theme.dart';
import 'package:honkai_star_retail/widgets/widgets.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Login screen shows when logged out', (tester) async {
    final api = ApiClient(baseUrl: 'http://localhost:0/api');
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: api),
          ChangeNotifierProvider(create: (_) => AuthService(api)),
          ChangeNotifierProvider(create: (_) => ResourceService(api)),
          ChangeNotifierProvider(create: (_) => CartService(api)),
          ChangeNotifierProvider(create: (_) => OrderService(api)),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('STAR RETAIL'), findsOneWidget);
    expect(find.text('START THE JOURNEY'), findsOneWidget);
    expect(find.text('USER'), findsOneWidget);

    // Validate the empty form
    await tester.ensureVisible(find.text('START THE JOURNEY'));
    await tester.tap(find.text('START THE JOURNEY'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Email is required'), findsOneWidget);
  });

  test('Rarity & Rupiah formatting', () {
    Resource r(double p) => Resource(
      id: '1',
      name: 'x',
      type: 'Credits',
      description: '',
      stock: 1,
      image: '',
      price: p,
    );
    expect(r(599000).rarity, 5);
    expect(r(149000).rarity, 4);
    expect(r(9900).rarity, 3);
    expect(formatRupiah(1249000), 'Rp 1,249,000');
    expect(formatRupiah(900), 'Rp 900');
  });

  test('CartService computes total & tax', () {
    final cart = CartService(ApiClient(baseUrl: 'http://localhost:0/api'));
    final res = Resource(
      id: 'a',
      name: 'Jade',
      type: 'Stellar Jade',
      description: '',
      stock: 10,
      image: '',
      price: 10000,
    );
    cart.addToCart(res, 2);
    cart.addToCart(res, 1);
    expect(cart.itemCount, 3);
    expect(cart.total, 30000);
    expect(cart.tax, 3000);
    expect(cart.grandTotal, 33000);
    cart.updateQuantity('a', 0);
    expect(cart.items, isEmpty);
  });

  testWidgets('ResourceCard shows stars by rarity', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 180,
          height: 280,
          child: ResourceCard(
            resource: Resource(
              id: '1',
              name: 'Eon Blade',
              type: 'Light Cone',
              description: '',
              stock: 0,
              image: '',
              price: 599000,
            ),
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
    expect(find.text('SOLD OUT'), findsOneWidget);
  });
}
