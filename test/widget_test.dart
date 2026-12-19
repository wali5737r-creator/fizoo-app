import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fizoo/features/auth/screens/auth_screens.dart';
import 'package:fizoo/features/cart/screens/cart_screen.dart';
import 'package:fizoo/features/home/screens/home_screen.dart';
import 'package:fizoo/features/products/screens/shop_screen.dart';
import 'package:fizoo/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget wrap(Widget child) =>
    ProviderScope(child: MaterialApp(home: child));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('splash shows Fizoo brand', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FizooApp()));
    expect(find.text('Fizoo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('home shows brand, rail and categories', (tester) async {
    await tester.pumpWidget(wrap(const HomeScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Fizoo'), findsWidgets);
    expect(find.textContaining('NEW COLLECTION'), findsOneWidget);
  });

  testWidgets('shop shows search and product grid', (tester) async {
    await tester.pumpWidget(wrap(const ShopScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('empty cart message', (tester) async {
    await tester.pumpWidget(wrap(const CartScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Your bag is empty.'), findsOneWidget);
  });

  testWidgets('auth screen login form', (tester) async {
    await tester.pumpWidget(wrap(const AuthScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Login'), findsWidgets);
    expect(find.text('Forgot password?'), findsOneWidget);
  });
}
