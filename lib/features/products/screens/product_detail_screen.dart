import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/data/app_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../cart/models/cart_item.dart';
import '../../cart/screens/cart_screen.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

Color hexColor(String hex) =>
    Color(int.parse(hex.replaceFirst('#', 'FF'), radix: 16));

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});
  @override
  ConsumerState<ProductDetailScreen> createState() => _State();
}

class _State extends ConsumerState<ProductDetailScreen> {
  int _colorIndex = 0;
  String? _size;
  int _imageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStoreProvider);
    final matches = state.products.where((p) => p.id == widget.productId);
    if (matches.isEmpty) {
      return const Scaffold(body: Center(child: Text('Product not found.')));
    }
    final p = matches.first;
    final reviews =
        state.reviews.where((r) => r.productId == p.id).toList();
    final avg = reviews.isEmpty
        ? 0.0
        : reviews.fold(0, (s, r) => s + r.stars) / reviews.length;
    final wished = state.wishlist.contains(p.id);
    final canAdd = _size != null && p.inStock;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name, style: serif(20)),
        actions: [
          IconButton(
            icon: Icon(wished ? Icons.favorite : Icons.favorite_border,
                color: wished ? AppColors.maroon : null),
            onPressed: () =>
                ref.read(appStoreProvider.notifier).toggleWishlist(p.id),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 0.92,
                    child: PageView.builder(
                      itemCount: p.images.length,
                      onPageChanged: (i) => setState(() => _imageIndex = i),
                      itemBuilder: (_, i) => ProductImage(url: p.images[i]),
                    ),
                  ),
                ),
                if (p.images.length > 1)
                  Positioned(
                    bottom: 12, left: 0, right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < p.images.length; i++)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _imageIndex ? 18 : 7, height: 7,
                            decoration: BoxDecoration(
                              color: i == _imageIndex
                                  ? AppColors.maroon
                                  : Colors.white70,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                // color dots on the right, like the reference design
                Positioned(
                  right: 14, top: 90,
                  child: Column(
                    children: [
                      for (var i = 0; i < p.colors.length; i++)
                        GestureDetector(
                          onTap: () => setState(() => _colorIndex = i),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            width: 24, height: 24,
                            decoration: BoxDecoration(
                              color: hexColor(p.colors[i]),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _colorIndex == i
                                    ? AppColors.maroon
                                    : Colors.white,
                                width: _colorIndex == i ? 3 : 2,
                              ),
                              boxShadow: const [
                                BoxShadow(blurRadius: 4, color: Colors.black26)
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(p.name, style: serif(30), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(rs(p.effectivePrice),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (p.salePrice != null) ...[
                  const SizedBox(width: 8),
                  Text(rs(p.price),
                      style: const TextStyle(
                          color: AppColors.muted,
                          decoration: TextDecoration.lineThrough)),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text('-${p.discountPercent}%'),
                    backgroundColor: AppColors.maroon,
                    labelStyle: const TextStyle(color: AppColors.gold, fontSize: 11),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ],
            ),
            if (reviews.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star, color: AppColors.goldDeep, size: 18),
                    Text(' ${avg.toStringAsFixed(1)} (${reviews.length} reviews)'),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Text(
              p.inStock ? 'In stock (${p.stock} left)' : 'Out of stock',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: p.inStock ? Colors.green.shade700 : Colors.red,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            Text('COLOR: ${p.colorNames.length > _colorIndex ? p.colorNames[_colorIndex] : ''}',
                style: const TextStyle(letterSpacing: 2, fontSize: 12, color: AppColors.muted)),
            const SizedBox(height: 14),
            const Text('SIZE',
                style: TextStyle(letterSpacing: 2, fontSize: 12, color: AppColors.muted)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final s in p.sizes)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: ChoiceChip(
                      label: Text(s),
                      selected: _size == s,
                      selectedColor: AppColors.ink,
                      labelStyle: TextStyle(
                          color: _size == s ? Colors.white : null,
                          fontWeight: FontWeight.bold),
                      onSelected: (_) => setState(() => _size = s),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              // Button turns maroon/gold once a size is selected
              style: FilledButton.styleFrom(
                backgroundColor: canAdd ? AppColors.maroon : Colors.grey.shade400,
                foregroundColor: canAdd ? AppColors.gold : Colors.white,
              ),
              onPressed: !p.inStock
                  ? null
                  : () {
                      if (_size == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please select a size first.')),
                        );
                        return;
                      }
                      ref.read(appStoreProvider.notifier).addToCart(CartItem(
                            productId: p.id, name: p.name, image: p.images.first,
                            unitPrice: p.effectivePrice,
                            colorName: p.colorNames.length > _colorIndex
                                ? p.colorNames[_colorIndex]
                                : 'Default',
                            size: _size!, quantity: 1,
                          ));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${p.name} added to bag.'),
                          action: SnackBarAction(
                            label: 'View Bag',
                            onPressed: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const CartScreen())),
                          ),
                        ),
                      );
                    },
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text(p.inStock ? 'Add to bag' : 'Out of stock'),
            ),
            const SizedBox(height: 20),
            Text(p.description, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Reviews', style: serif(22)),
                TextButton.icon(
                  icon: const Icon(Icons.rate_review_outlined),
                  label: const Text('Write review'),
                  onPressed: () => _writeReview(context, p),
                ),
              ],
            ),
            if (reviews.isEmpty)
              const Text('No reviews yet. Be the first to review.',
                  style: TextStyle(color: AppColors.muted)),
            for (final r in reviews)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.maroon,
                    child: Text(r.userName.characters.first,
                        style: const TextStyle(color: AppColors.gold)),
                  ),
                  title: Row(
                    children: [
                      Expanded(child: Text(r.userName)),
                      for (var i = 0; i < 5; i++)
                        Icon(i < r.stars ? Icons.star : Icons.star_border,
                            size: 15, color: AppColors.goldDeep),
                    ],
                  ),
                  subtitle: Text(r.comment),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _writeReview(BuildContext context, Product p) {
    final user = ref.read(appStoreProvider).currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to write a review.')),
      );
      return;
    }
    var stars = 5;
    final comment = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Review ${p.name}', style: serif(22)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      icon: Icon(i <= stars ? Icons.star : Icons.star_border,
                          color: AppColors.goldDeep, size: 32),
                      onPressed: () => setSheet(() => stars = i),
                    ),
                ],
              ),
              TextField(
                controller: comment, maxLines: 3,
                decoration: const InputDecoration(hintText: 'Write your review...'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  ref.read(appStoreProvider.notifier).addReview(Review(
                        id: 'r${DateTime.now().millisecondsSinceEpoch}',
                        productId: p.id, userEmail: user.email,
                        userName: user.name, stars: stars,
                        comment: comment.text.trim(),
                        createdAt: DateTime.now(),
                      ));
                  Navigator.pop(ctx);
                },
                child: const Text('Submit review'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
