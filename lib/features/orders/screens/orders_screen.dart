import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/data/app_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../products/widgets/product_card.dart';
import '../models/order.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStoreProvider);
    final me = state.currentUser;
    final orders = me == null
        ? <ShopOrder>[]
        : state.orders.where((o) => o.userEmail == me.email).toList();
    return Scaffold(
      appBar: AppBar(title: Text('My Orders', style: serif(22))),
      body: me == null
          ? const Center(child: Text('Please login to see your orders.'))
          : orders.isEmpty
              ? const Center(child: Text('No orders yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (_, i) => OrderCard(order: orders[i]),
                ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final ShopOrder order;
  final VoidCallback? onTap;
  const OrderCard({super.key, required this.order, this.onTap});

  Color get _statusColor => switch (order.status) {
        'Delivered' => Colors.green,
        'Cancelled' => Colors.red,
        'Shipped' => Colors.blue,
        'Confirmed' => AppColors.goldDeep,
        _ => AppColors.muted,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap ??
            () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.id))),
        title: Text('Order ${order.id}', style: serif(18)),
        subtitle: Text(
            '${order.items.fold(0, (s, i) => s + i.quantity)} items · ${order.paymentMethod}\n${rs(order.total)}'),
        trailing: Chip(
          label: Text(order.status,
              style: TextStyle(color: _statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
          side: BorderSide(color: _statusColor),
        ),
      ),
    );
  }
}

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStoreProvider);
    final matches = state.orders.where((o) => o.id == orderId);
    if (matches.isEmpty) {
      return const Scaffold(body: Center(child: Text('Order not found.')));
    }
    final o = matches.first;
    const steps = ['Pending', 'Confirmed', 'Shipped', 'Delivered'];
    final stepIndex = steps.indexOf(o.status);

    return Scaffold(
      appBar: AppBar(title: Text('Order ${o.id}', style: serif(22))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (o.status == 'Cancelled')
            const Card(
              color: Color(0xFFFDECEA),
              child: ListTile(
                leading: Icon(Icons.cancel, color: Colors.red),
                title: Text('This order was cancelled.'),
              ),
            )
          else
            Row(
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor:
                            i <= stepIndex ? AppColors.maroon : Colors.grey.shade300,
                        child: Icon(
                          i <= stepIndex ? Icons.check : Icons.circle,
                          size: 15,
                          color: i <= stepIndex ? AppColors.gold : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(steps[i], style: const TextStyle(fontSize: 10)),
                    ],
                  ),
                  if (i < steps.length - 1)
                    Expanded(
                      child: Container(
                        height: 3,
                        margin: const EdgeInsets.only(bottom: 20),
                        color: i < stepIndex
                            ? AppColors.maroon
                            : Colors.grey.shade300,
                      ),
                    ),
                ],
              ],
            ),
          const SizedBox(height: 22),
          Text('Items', style: serif(20)),
          for (final item in o.items)
            Card(
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                      width: 46, height: 56,
                      child: ProductImage(url: item.image)),
                ),
                title: Text(item.name),
                subtitle: Text('${item.colorName} · Size ${item.size} · x${item.quantity}'),
                trailing: Text(rs(item.lineTotal)),
              ),
            ),
          const SizedBox(height: 16),
          _row('Subtotal', rs(o.subtotal)),
          if (o.discount > 0) _row('Discount', '- ${rs(o.discount)}'),
          _row('Delivery', o.delivery == 0 ? 'FREE' : rs(o.delivery)),
          const Divider(),
          _row('Total', rs(o.total), bold: true),
          const SizedBox(height: 18),
          Text('Delivery details', style: serif(20)),
          const SizedBox(height: 8),
          Text('${o.customerName}\n${o.phone}\n${o.address}, ${o.city}'),
          const SizedBox(height: 14),
          Text('Payment', style: serif(20)),
          const SizedBox(height: 8),
          Text(o.paymentMethod +
              (o.paymentReference.isNotEmpty
                  ? '\nReference: ${o.paymentReference}'
                  : '') +
              (o.paymentMethod == 'Cash on Delivery'
                  ? ''
                  : o.paymentVerified
                      ? '\nPayment verified ✓'
                      : '\nPayment verification pending')),
        ],
      ),
    );
  }

  Widget _row(String l, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l, style: TextStyle(fontWeight: bold ? FontWeight.bold : null)),
            Text(v, style: TextStyle(fontWeight: bold ? FontWeight.bold : null)),
          ],
        ),
      );
}
