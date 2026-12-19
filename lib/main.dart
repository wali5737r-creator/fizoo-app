import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'core/constants/app_constants.dart';
import 'core/data/app_store.dart';
import 'core/theme/app_theme.dart';
import 'features/cart/screens/cart_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/products/screens/shop_screen.dart';
import 'features/profile/screens/profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase is intentionally NOT initialized yet: AppConstants.useFirebase
  // is false until Muhammad creates the Fizoo Firebase project and adds
  // google-services.json. The app runs on the local repository meanwhile.
  runApp(const ProviderScope(child: FizooApp()));
}

class FizooApp extends ConsumerWidget {
  const FizooApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(appStoreProvider.select((s) => s.darkMode));
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: fizooTheme(Brightness.light),
      darkTheme: fizooTheme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const MainShell()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.maroon,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Fizoo',
                style: serif(64, color: AppColors.gold, weight: FontWeight.w600)),
            const SizedBox(height: 10),
            const Text(
              AppConstants.tagline,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, letterSpacing: 1),
            ),
            const SizedBox(height: 34),
            const CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});
  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;
  static const _pages = [
    HomeScreen(),
    ShopScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  Future<void> _whatsapp() async {
    final number = ref.read(appStoreProvider).settings.whatsappNumber;
    final uri = Uri.parse(
        'https://wa.me/$number?text=${Uri.encodeComponent('Assalam-o-Alaikum Fizoo! Mujhe product ke baray me poochna hai.')}');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('WhatsApp could not be opened.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(appStoreProvider.select((s) => s.cartCount));
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.whatsapp,
        foregroundColor: Colors.white,
        onPressed: _whatsapp,
        tooltip: 'Chat on WhatsApp',
        child: const Icon(Icons.chat),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.home_outlined), label: 'Home'),
          const NavigationDestination(
              icon: Icon(Icons.storefront_outlined), label: 'Shop'),
          NavigationDestination(
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            label: 'Bag',
          ),
          const NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
