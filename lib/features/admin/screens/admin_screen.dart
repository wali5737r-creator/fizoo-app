import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/data/app_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../cart/models/cart_item.dart';
import '../../orders/models/order.dart';
import '../../orders/screens/orders_screen.dart';
import '../../products/models/product.dart';
import '../../products/widgets/product_card.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appStoreProvider).currentUser;
    if (user == null || !user.isAdmin) {
      return const Scaffold(
        body: Center(child: Text('Admin access only. Please login as admin.')),
      );
    }
    return DefaultTabController(
      length: 8,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Admin Panel', style: serif(22)),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Dashboard'),
              Tab(text: 'Products'),
              Tab(text: 'Categories'),
              Tab(text: 'Orders'),
              Tab(text: 'Coupons'),
              Tab(text: 'Settings'),
              Tab(text: 'Users'),
              Tab(text: 'Reviews'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _DashboardTab(),
            _ProductsTab(),
            _CategoriesTab(),
            _OrdersTab(),
            _CouponsTab(),
            _SettingsTab(),
            _UsersTab(),
            _ReviewsTab(),
          ],
        ),
      ),
    );
  }
}

class _DashboardTab extends ConsumerWidget {
  const _DashboardTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStoreProvider);
    final today = DateTime.now();
    final todayOrders = s.orders.where((o) =>
        o.createdAt.year == today.year &&
        o.createdAt.month == today.month &&
        o.createdAt.day == today.day).length;
    final totalSale = s.orders
        .where((o) => o.status != 'Cancelled')
        .fold(0.0, (sum, o) => sum + o.total);
    final pending = s.orders.where((o) => o.status == 'Pending').length;

    Widget stat(String label, String value, IconData icon) => Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(icon, color: AppColors.maroon, size: 28),
                  const SizedBox(height: 8),
                  Text(value, style: serif(20), textAlign: TextAlign.center),
                  Text(label,
                      style: const TextStyle(color: AppColors.muted, fontSize: 12),
                      textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          stat("Today's orders", '$todayOrders', Icons.today_outlined),
          const SizedBox(width: 10),
          stat('Pending orders', '$pending', Icons.hourglass_top_outlined),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          stat('Total sale', rs(totalSale), Icons.payments_outlined),
          const SizedBox(width: 10),
          stat('Products', '${s.products.length}', Icons.checkroom_outlined),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          stat('Customers', '${s.users.length}', Icons.people_outline),
          const SizedBox(width: 10),
          stat('Newsletter', '${s.newsletterEmails.length}', Icons.mail_outline),
        ]),
        const SizedBox(height: 20),
        Text('Recent orders', style: serif(22)),
        const SizedBox(height: 10),
        if (s.orders.isEmpty) const Text('No orders yet.'),
        for (final o in s.orders.take(5)) OrderCard(order: o),
      ],
    );
  }
}

class _ProductsTab extends ConsumerWidget {
  const _ProductsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStoreProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.maroon,
        foregroundColor: AppColors.gold,
        onPressed: () => _editProduct(context, ref, null),
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: s.products.length,
        itemBuilder: (_, i) {
          final p = s.products[i];
          return Card(
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(width: 46, height: 56,
                    child: ProductImage(url: p.images.first)),
              ),
              title: Text(p.name),
              subtitle: Text(
                  '${p.category} · ${p.gender} · ${rs(p.effectivePrice)} · Stock ${p.stock}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _editProduct(context, ref, p),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirm(context, 'Delete ${p.name}?', () =>
                        ref.read(appStoreProvider.notifier).deleteProduct(p.id)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _editProduct(BuildContext context, WidgetRef ref, Product? existing) {
    final s = ref.read(appStoreProvider);
    final name = TextEditingController(text: existing?.name ?? '');
    final price = TextEditingController(text: existing?.price.toStringAsFixed(0) ?? '');
    final sale = TextEditingController(
        text: existing?.salePrice?.toStringAsFixed(0) ?? '');
    final stock = TextEditingController(text: '${existing?.stock ?? 10}');
    final imageUrl = TextEditingController(text: existing?.images.first ?? '');
    final description = TextEditingController(text: existing?.description ?? '');
    var category = existing?.category ?? s.categories.first;
    var gender = existing?.gender ?? 'Unisex';
    var featured = existing?.featured ?? false;
    String? pickedPath;

    showModalBottomSheet(
      context: context, isScrollControlled: true, showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              24, 8, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(existing == null ? 'Add product' : 'Edit product',
                    style: serif(24)),
                const SizedBox(height: 16),
                TextField(controller: name,
                    decoration: const InputDecoration(labelText: 'Product name')),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: s.categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setSheet(() => category = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: gender,
                      decoration: const InputDecoration(labelText: 'For'),
                      items: const ['Men', 'Women', 'Unisex']
                          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                          .toList(),
                      onChanged: (v) => setSheet(() => gender = v!),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextField(controller: price,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Price (Rs.)'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: sale,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Sale price (optional)'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: stock,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Stock'))),
                ]),
                const SizedBox(height: 12),
                TextField(controller: imageUrl,
                    decoration: const InputDecoration(
                        labelText: 'Photo URL (or upload below)')),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(pickedPath == null ? 'Upload photo' : 'Photo selected ✓'),
                  onPressed: () async {
                    final picked = await ImagePicker()
                        .pickImage(source: ImageSource.gallery);
                    if (picked != null) setSheet(() => pickedPath = picked.path);
                  },
                ),
                const SizedBox(height: 12),
                TextField(controller: description, maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Description')),
                SwitchListTile(
                  title: const Text('Featured (home rail)'),
                  value: featured,
                  onChanged: (v) => setSheet(() => featured = v),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () {
                    final img = pickedPath ?? imageUrl.text.trim();
                    if (name.text.trim().isEmpty || price.text.trim().isEmpty || img.isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                          content: Text('Name, price and photo are required.')));
                      return;
                    }
                    final product = Product(
                      id: existing?.id ??
                          'p${DateTime.now().millisecondsSinceEpoch}',
                      name: name.text.trim(),
                      category: category, gender: gender,
                      price: double.tryParse(price.text) ?? 0,
                      salePrice: sale.text.trim().isEmpty
                          ? null
                          : double.tryParse(sale.text),
                      images: [img, ...?existing?.images.skip(1)],
                      colors: existing?.colors ?? const ['#1A1512'],
                      colorNames: existing?.colorNames ?? const ['Default'],
                      sizes: existing?.sizes ?? AppConstants.sizes,
                      stock: int.tryParse(stock.text) ?? 0,
                      description: description.text.trim(),
                      featured: featured,
                    );
                    ref.read(appStoreProvider.notifier).upsertProduct(product);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save product'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoriesTab extends ConsumerWidget {
  const _CategoriesTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStoreProvider);
    final controller = TextEditingController();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(children: [
            Expanded(child: TextField(controller: controller,
                decoration: const InputDecoration(hintText: 'New category name'))),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  ref.read(appStoreProvider.notifier)
                      .addCategory(controller.text.trim());
                  controller.clear();
                }
              },
              child: const Text('Add'),
            ),
          ]),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              children: [
                for (final c in s.categories)
                  Card(
                    child: ListTile(
                      title: Text(c),
                      subtitle: Text(
                          '${s.products.where((p) => p.category == c).length} products'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirm(context, 'Delete category $c?', () =>
                            ref.read(appStoreProvider.notifier).deleteCategory(c)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdersTab extends ConsumerWidget {
  const _OrdersTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStoreProvider);
    if (s.orders.isEmpty) return const Center(child: Text('No orders yet.'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: s.orders.length,
      itemBuilder: (_, i) {
        final o = s.orders[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Order ${o.id}', style: serif(18)),
                    Text(rs(o.total),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Text('${o.customerName} · ${o.phone}\n${o.address}, ${o.city}'),
                Text('Payment: ${o.paymentMethod}'
                    '${o.paymentReference.isNotEmpty ? ' · Ref: ${o.paymentReference}' : ''}'
                    '${o.paymentMethod == 'Cash on Delivery' ? '' : o.paymentVerified ? ' · Verified ✓' : ' · Not verified'}'),
                if (o.paymentScreenshotPath.isNotEmpty && !kIsWeb)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(o.paymentScreenshotPath),
                          height: 150, fit: BoxFit.cover),
                    ),
                  ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: [
                    for (final status in AppConstants.orderStatuses)
                      ChoiceChip(
                        label: Text(status),
                        selected: o.status == status,
                        onSelected: (_) => ref
                            .read(appStoreProvider.notifier)
                            .setOrderStatus(o.id, status),
                      ),
                    if (o.paymentMethod != 'Cash on Delivery' && !o.paymentVerified)
                      ActionChip(
                        avatar: const Icon(Icons.verified_outlined, size: 16),
                        label: const Text('Verify payment'),
                        onPressed: () => ref
                            .read(appStoreProvider.notifier)
                            .verifyPayment(o.id),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.visibility_outlined, size: 16),
                      label: const Text('Details'),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => OrderDetailScreen(orderId: o.id))),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CouponsTab extends ConsumerWidget {
  const _CouponsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStoreProvider);
    final code = TextEditingController();
    final percent = TextEditingController();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(children: [
            Expanded(child: TextField(controller: code,
                decoration: const InputDecoration(hintText: 'Code e.g. EID20'))),
            const SizedBox(width: 10),
            SizedBox(width: 90, child: TextField(controller: percent,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '% off'))),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: () {
                final pct = int.tryParse(percent.text) ?? 0;
                if (code.text.trim().isNotEmpty && pct > 0) {
                  ref.read(appStoreProvider.notifier).upsertCoupon(Coupon(
                      code: code.text.trim().toUpperCase(),
                      discountPercent: pct));
                  code.clear(); percent.clear();
                }
              },
              child: const Text('Add'),
            ),
          ]),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              children: [
                for (final c in s.coupons)
                  Card(
                    child: ListTile(
                      title: Text(c.code),
                      subtitle: Text(
                          '${c.discountPercent}% off${c.expiry != null ? ' · expires ${c.expiry!.day}/${c.expiry!.month}/${c.expiry!.year}' : ''}'),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        Switch(
                          value: c.active,
                          onChanged: (v) => ref
                              .read(appStoreProvider.notifier)
                              .upsertCoupon(Coupon(
                                  code: c.code,
                                  discountPercent: c.discountPercent,
                                  active: v, expiry: c.expiry)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => ref
                              .read(appStoreProvider.notifier)
                              .deleteCoupon(c.code),
                        ),
                      ]),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTab extends ConsumerStatefulWidget {
  const _SettingsTab();
  @override
  ConsumerState<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends ConsumerState<_SettingsTab> {
  final Map<String, TextEditingController> _c = {};
  bool _init = false;

  TextEditingController _ctrl(String key, String value) =>
      _c.putIfAbsent(key, () => TextEditingController(text: value));

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStoreProvider).settings;
    if (!_init) _init = true;
    Widget field(String key, String label, String value,
            {TextInputType? keyboard}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            controller: _ctrl(key, value),
            keyboardType: keyboard,
            decoration: InputDecoration(labelText: label),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Delivery', style: serif(20)),
        const SizedBox(height: 12),
        field('delivery', 'Delivery charges (Rs.)',
            s.deliveryCharges.toStringAsFixed(0),
            keyboard: TextInputType.number),
        field('freeThreshold', 'Free delivery above (Rs.)',
            s.freeDeliveryThreshold.toStringAsFixed(0),
            keyboard: TextInputType.number),
        Text('JazzCash (manual payment)', style: serif(20)),
        const SizedBox(height: 12),
        field('jazzNumber', 'JazzCash number', s.jazzCashNumber,
            keyboard: TextInputType.phone),
        field('jazzTitle', 'JazzCash account title', s.jazzCashTitle),
        Text('Bank (manual payment)', style: serif(20)),
        const SizedBox(height: 12),
        field('bankName', 'Bank name', s.bankName),
        field('bankTitle', 'Account title', s.bankAccountTitle),
        field('bankNumber', 'Account / IBAN number', s.bankAccountNumber),
        Text('Shop', style: serif(20)),
        const SizedBox(height: 12),
        field('whatsapp', 'WhatsApp number (with 92)', s.whatsappNumber,
            keyboard: TextInputType.phone),
        field('address', 'Shop address', s.shopAddress),
        field('timings', 'Shop timings', s.shopTimings),
        field('marquee', 'Home offer strip text', s.marqueeText),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            ref.read(appStoreProvider.notifier).updateSettings(ShopSettings(
                  deliveryCharges: double.tryParse(_c['delivery']!.text) ?? 250,
                  freeDeliveryThreshold:
                      double.tryParse(_c['freeThreshold']!.text) ?? 5000,
                  jazzCashNumber: _c['jazzNumber']!.text.trim(),
                  jazzCashTitle: _c['jazzTitle']!.text.trim(),
                  bankName: _c['bankName']!.text.trim(),
                  bankAccountTitle: _c['bankTitle']!.text.trim(),
                  bankAccountNumber: _c['bankNumber']!.text.trim(),
                  whatsappNumber: _c['whatsapp']!.text.trim(),
                  shopAddress: _c['address']!.text.trim(),
                  shopTimings: _c['timings']!.text.trim(),
                  marqueeText: _c['marquee']!.text,
                ));
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings saved.')));
          },
          child: const Text('Save settings'),
        ),
      ],
    );
  }
}

class _UsersTab extends ConsumerWidget {
  const _UsersTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStoreProvider);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: s.users.length,
      itemBuilder: (_, i) {
        final u = s.users[i];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.maroon,
              child: Text(u.name.characters.first,
                  style: const TextStyle(color: AppColors.gold)),
            ),
            title: Text(u.name),
            subtitle: Text('${u.email} · ${u.phone}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              const Text('Admin'),
              Switch(
                value: u.isAdmin,
                onChanged: (v) =>
                    ref.read(appStoreProvider.notifier).setAdmin(u.email, v),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class _ReviewsTab extends ConsumerWidget {
  const _ReviewsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStoreProvider);
    if (s.reviews.isEmpty) return const Center(child: Text('No reviews yet.'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: s.reviews.length,
      itemBuilder: (_, i) {
        final r = s.reviews[i];
        final product =
            s.products.where((p) => p.id == r.productId).firstOrNull;
        return Card(
          child: ListTile(
            title: Text('${r.userName} · ${'★' * r.stars}'),
            subtitle: Text('${product?.name ?? r.productId}\n${r.comment}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirm(context, 'Delete this review?', () =>
                  ref.read(appStoreProvider.notifier).deleteReview(r.id)),
            ),
          ),
        );
      },
    );
  }
}

void _confirm(BuildContext context, String message, VoidCallback onYes) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Are you sure?'),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            onYes();
            Navigator.pop(ctx);
          },
          child: const Text('Yes'),
        ),
      ],
    ),
  );
}
