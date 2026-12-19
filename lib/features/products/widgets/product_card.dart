import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/data/app_store.dart';
import '../../../core/theme/app_theme.dart';
import '../models/product.dart';
import '../screens/product_detail_screen.dart';

class ProductImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  const ProductImage({super.key, required this.url, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    if (url.startsWith('file://') || url.startsWith('/')) {
      return Image.network(url, fit: fit,
          errorBuilder: (_, _, _) => const _Placeholder());
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      memCacheWidth: 600,
      placeholder: (_, _) => Container(
        color: AppColors.creamCard,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (_, _, _) => const _Placeholder(),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();
  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.creamCard,
        child: const Center(
          child: Icon(Icons.checkroom, size: 48, color: AppColors.muted),
        ),
      );
}

class ProductCard extends ConsumerWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wished = ref.watch(
        appStoreProvider.select((s) => s.wishlist.contains(product.id)));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ProductDetailScreen(productId: product.id)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(url: product.images.first),
                  if (product.discountPercent > 0)
                    Positioned(
                      top: 8, left: 8,
                      child: Chip(
                        label: Text('-${product.discountPercent}%'),
                        backgroundColor: AppColors.maroon,
                        labelStyle: const TextStyle(color: AppColors.gold, fontSize: 11),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  if (!product.inStock)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black45,
                        child: const Center(
                          child: Text('Out of Stock',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 4, right: 4,
                    child: IconButton(
                      icon: Icon(wished ? Icons.favorite : Icons.favorite_border,
                          color: wished ? AppColors.maroon : Colors.white,
                          shadows: const [Shadow(blurRadius: 6, color: Colors.black54)]),
                      onPressed: () => ref
                          .read(appStoreProvider.notifier)
                          .toggleWishlist(product.id),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: serif(16)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(rs(product.effectivePrice),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (product.salePrice != null) ...[
                        const SizedBox(width: 6),
                        Text(rs(product.price),
                            style: const TextStyle(
                                color: AppColors.muted,
                                decoration: TextDecoration.lineThrough,
                                fontSize: 12)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
