import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/app_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../cart/screens/cart_screen.dart';
import '../../products/screens/shop_screen.dart';
import '../../products/widgets/product_card.dart';
import '../../profile/screens/profile_screen.dart';
import '../../wishlist/screens/wishlist_screen.dart';
import '../widgets/rail_carousel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _newsletter = TextEditingController();

  @override
  void dispose() {
    _newsletter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStoreProvider);
    final featured = state.products.where((p) => p.featured).toList();
    final rail = featured.isEmpty ? state.products.take(6).toList() : featured;
    final sale = state.products.where((p) => p.salePrice != null).toList();

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 90,
        leading: TextButton(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const InfoScreen(about: true))),
          child: const Text('ABOUT',
              style: TextStyle(letterSpacing: 2, fontSize: 11, color: AppColors.muted)),
        ),
        title: Text('Fizoo', style: serif(28, weight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ShopScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const WishlistScreen())),
          ),
          IconButton(
            icon: Badge(
              label: Text('${state.cartCount}'),
              isLabelVisible: state.cartCount > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CartScreen())),
          ),
        ],
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'NEW COLLECTION      HEAVYWEIGHT FLEECE',
              textAlign: TextAlign.center,
              style: TextStyle(letterSpacing: 2.5, fontSize: 11, color: AppColors.muted),
            ),
          ),
          RailCarousel(products: rail),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: TextButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ShopScreen())),
                child: const Text('Shop the collection  →'),
              ),
            ),
          ),
          MarqueeStrip(text: state.settings.marqueeText),
          const SizedBox(height: 20),
          // Men / Women
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: _GenderCard(
                  label: 'MEN', icon: Icons.man,
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const ShopScreen(initialGender: 'Men'))),
                )),
                const SizedBox(width: 12),
                Expanded(child: _GenderCard(
                  label: 'WOMEN', icon: Icons.woman,
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const ShopScreen(initialGender: 'Women'))),
                )),
              ],
            ),
          ),
          // Category sections with View All
          for (final cat in state.categories) ...[
            _SectionHeader(
              title: cat,
              onViewAll: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ShopScreen(initialCategory: cat))),
            ),
            SizedBox(
              height: 290,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount:
                    state.products.where((p) => p.category == cat).length,
                itemBuilder: (_, i) {
                  final items =
                      state.products.where((p) => p.category == cat).toList();
                  return SizedBox(
                    width: 180,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ProductCard(product: items[i]),
                    ),
                  );
                },
              ),
            ),
          ],
          if (sale.isNotEmpty) ...[
            _SectionHeader(
              title: 'Sale',
              onViewAll: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const ShopScreen(saleOnly: true))),
            ),
            SizedBox(
              height: 290,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: sale.length,
                itemBuilder: (_, i) => SizedBox(
                  width: 180,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: ProductCard(product: sale[i]),
                  ),
                ),
              ),
            ),
          ],
          // Newsletter
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.maroon,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Get exclusive deals and early access to new products',
                    style: serif(20, color: AppColors.gold)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newsletter,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                            hintText: 'Email address'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.maroonDark),
                      onPressed: () {
                        final email = _newsletter.text.trim();
                        if (!email.contains('@')) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Enter a valid email.')));
                          return;
                        }
                        ref.read(appStoreProvider.notifier)
                            .subscribeNewsletter(email);
                        _newsletter.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Subscribed. Welcome to Fizoo!')));
                      },
                      child: const Text('SIGN UP'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Footer
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Fizoo', style: serif(26, weight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(state.settings.shopAddress,
                    style: const TextStyle(color: AppColors.muted)),
                Text('Open ${state.settings.shopTimings}',
                    style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 18,
                  children: [
                    _FooterLink('New arrivals', () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ShopScreen()))),
                    _FooterLink('Pants', () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) =>
                            const ShopScreen(initialCategory: 'Pants')))),
                    _FooterLink('All products', () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ShopScreen()))),
                    _FooterLink('About', () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) =>
                            const InfoScreen(about: true)))),
                    _FooterLink('Return policy', () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) =>
                            const InfoScreen(about: false)))),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('© Fizoo. Delivery all over Pakistan.',
                    style: TextStyle(color: AppColors.muted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _GenderCard({required this.label, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Column(
              children: [
                Icon(icon, size: 34, color: AppColors.maroon),
                const SizedBox(height: 8),
                Text(label,
                    style: const TextStyle(
                        letterSpacing: 3, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      );
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;
  const _SectionHeader({required this.title, required this.onViewAll});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 12, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: serif(24)),
            TextButton(onPressed: onViewAll, child: const Text('VIEW ALL')),
          ],
        ),
      );
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _FooterLink(this.label, this.onTap);
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(label,
              style: const TextStyle(decoration: TextDecoration.underline)),
        ),
      );
}
