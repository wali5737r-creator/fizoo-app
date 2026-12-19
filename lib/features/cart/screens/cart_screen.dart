import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/data/app_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../checkout/screens/checkout_sheet.dart';
import '../../products/widgets/product_card.dart';
import '../models/cart_item.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});
  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _couponText = TextEditingController();
  Coupon? _coupon;
  String? _couponMsg;

  @override
  void dispose() {
    _couponText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStoreProvider);
    final sub = Pricing.subtotal(state.cart);
    final disc = Pricing.discount(sub, _coupon);
    final del = state.cart.isEmpty ? 0.0 : Pricing.delivery(sub - disc, state.settings);
    final total = sub - disc + del;

    return Scaffold(
      appBar: AppBar(title: Text('Your Bag (${state.cartCount})', style: serif(22))),
      body: state.cart.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.muted),
                  SizedBox(height: 12),
                  Text('Your bag is empty.'),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.cart.length,
                    itemBuilder: (_, i) {
                      final item = state.cart[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 64, height: 76,
                                  child: ProductImage(url: item.image),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.name, style: serif(17)),
                                    Text('${item.colorName} · Size ${item.size}',
                                        style: const TextStyle(color: AppColors.muted)),
                                    Text(rs(item.lineTotal),
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle_outline),
                                        onPressed: () => ref
                                            .read(appStoreProvider.notifier)
                                            .setCartQuantity(item.key, item.quantity - 1),
                                      ),
                                      Text('${item.quantity}',
                                          style: const TextStyle(fontWeight: FontWeight.bold)),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle_outline),
                                        onPressed: () => ref
                                            .read(appStoreProvider.notifier)
                                            .setCartQuantity(item.key, item.quantity + 1),
                                      ),
                                    ],
                                  ),
                                  TextButton(
                                    onPressed: () => ref
                                        .read(appStoreProvider.notifier)
                                        .setCartQuantity(item.key, 0),
                                    child: const Text('Remove'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _couponText,
                              decoration: const InputDecoration(
                                  hintText: 'Coupon code (try FIZOO10)'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () {
                              final c = ref
                                  .read(appStoreProvider.notifier)
                                  .findCoupon(_couponText.text);
                              setState(() {
                                if (c == null) {
                                  _coupon = null;
                                  _couponMsg = 'Invalid coupon code.';
                                } else if (!c.isValid) {
                                  _coupon = null;
                                  _couponMsg = 'This coupon has expired.';
                                } else {
                                  _coupon = c;
                                  _couponMsg = '${c.code} applied: ${c.discountPercent}% off.';
                                }
                              });
                            },
                            child: const Text('Apply'),
                          ),
                        ],
                      ),
                      if (_couponMsg != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(_couponMsg!,
                                style: TextStyle(
                                    color: _coupon == null ? Colors.red : Colors.green.shade700)),
                          ),
                        ),
                      const SizedBox(height: 14),
                      _row('Subtotal', rs(sub)),
                      if (disc > 0) _row('Discount', '- ${rs(disc)}'),
                      _row('Delivery',
                          del == 0 ? 'FREE' : rs(del)),
                      if (del > 0)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Add ${rs(state.settings.freeDeliveryThreshold - (sub - disc))} more for free delivery.',
                            style: const TextStyle(color: AppColors.muted, fontSize: 12),
                          ),
                        ),
                      const Divider(),
                      _row('Total', rs(total), bold: true),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => showCheckoutSheet(context, coupon: _coupon),
                          child: const Text('Checkout  →'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text('Cash on Delivery · JazzCash · Bank Transfer',
                          style: TextStyle(color: AppColors.muted, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : null, fontSize: bold ? 17 : null)),
            Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : null, fontSize: bold ? 17 : null)),
          ],
        ),
      );
}
