import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/app_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../admin/screens/admin_screen.dart';
import '../../auth/screens/auth_screens.dart';
import '../../orders/screens/orders_screen.dart';
import '../../wishlist/screens/wishlist_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStoreProvider);
    final user = state.currentUser;
    final unread = state.notifications
        .where((n) => !n.read && (n.userEmail == user?.email || n.userEmail == ''))
        .length;

    return Scaffold(
      appBar: AppBar(title: Text('Profile', style: serif(22))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (user == null) ...[
            const Center(child: FizooLogo(fontSize: 36)),
            const SizedBox(height: 18),
            const Text('Login to manage orders, addresses and wishlist.',
                textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AuthScreen())),
              child: const Text('Login / Sign Up'),
            ),
          ] else ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.maroon,
                  child: Text(user.name.characters.first,
                      style: const TextStyle(color: AppColors.gold, fontSize: 20)),
                ),
                title: Text(user.name, style: serif(20)),
                subtitle: Text('${user.email}${user.isAdmin ? ' · Admin' : ''}'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editProfile(context, ref),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (user.isAdmin)
              Card(
                color: AppColors.maroon,
                child: ListTile(
                  leading: const Icon(Icons.admin_panel_settings, color: AppColors.gold),
                  title: const Text('Admin Panel',
                      style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Products, orders, coupons, settings',
                      style: TextStyle(color: Colors.white70)),
                  trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.gold, size: 16),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AdminScreen())),
                ),
              ),
            _tile(context, Icons.receipt_long_outlined, 'My Orders', () =>
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const OrdersScreen()))),
            _tile(context, Icons.favorite_border, 'Wishlist', () =>
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const WishlistScreen()))),
            _tile(context, Icons.location_on_outlined, 'Saved Addresses', () =>
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AddressesScreen()))),
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: const Text('Notifications'),
                trailing: unread > 0
                    ? Badge(label: Text('$unread'))
                    : const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const NotificationsScreen())),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark mode'),
              value: state.darkMode,
              onChanged: (v) =>
                  ref.read(appStoreProvider.notifier).setDarkMode(v),
            ),
          ),
          _tile(context, Icons.assignment_return_outlined, 'Return / Exchange Policy',
              () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const InfoScreen(about: false)))),
          _tile(context, Icons.info_outline, 'About & Contact', () =>
              Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const InfoScreen(about: true)))),
          if (user != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => ref.read(appStoreProvider.notifier).logout(),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, VoidCallback onTap) =>
      Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(label),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: onTap,
        ),
      );

  void _editProfile(BuildContext context, WidgetRef ref) {
    final user = ref.read(appStoreProvider).currentUser!;
    final name = TextEditingController(text: user.name);
    final phone = TextEditingController(text: user.phone);
    showModalBottomSheet(
      context: context, isScrollControlled: true, showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 8, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Edit profile', style: serif(24)),
            const SizedBox(height: 16),
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 12),
            TextField(controller: phone, keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile number')),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                ref.read(appStoreProvider.notifier)
                    .updateProfile(name: name.text.trim(), phone: phone.text.trim());
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appStoreProvider).currentUser;
    final controller = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: Text('Saved Addresses', style: serif(22))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: (user == null || user.addresses.isEmpty)
                  ? const Center(child: Text('No saved addresses yet.'))
                  : ListView(
                      children: [
                        for (final a in user.addresses)
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.location_on_outlined),
                              title: Text(a),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => ref
                                    .read(appStoreProvider.notifier)
                                    .removeAddress(a),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(hintText: 'Add new address...'),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () {
                    ref.read(appStoreProvider.notifier).addAddress(controller.text);
                    controller.clear();
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStoreProvider);
    final me = state.currentUser;
    final items = state.notifications
        .where((n) => n.userEmail == me?.email || n.userEmail == '')
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications', style: serif(22)),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(appStoreProvider.notifier).markNotificationsRead(),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: items.isEmpty
          ? const Center(child: Text('No notifications yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final n = items[i];
                return Card(
                  child: ListTile(
                    leading: Icon(
                      n.read ? Icons.notifications_none : Icons.notifications_active,
                      color: n.read ? AppColors.muted : AppColors.maroon,
                    ),
                    title: Text(n.title,
                        style: TextStyle(
                            fontWeight: n.read ? null : FontWeight.bold)),
                    subtitle: Text(n.body),
                  ),
                );
              },
            ),
    );
  }
}

/// About/Contact (about=true) or Return/Exchange policy (about=false).
class InfoScreen extends ConsumerWidget {
  final bool about;
  const InfoScreen({super.key, required this.about});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStoreProvider).settings;
    return Scaffold(
      appBar: AppBar(
          title: Text(about ? 'About & Contact' : 'Return / Exchange Policy',
              style: serif(22))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (about) ...[
              const Center(child: FizooLogo(fontSize: 36)),
              const SizedBox(height: 20),
              Text('About Fizoo', style: serif(24)),
              const SizedBox(height: 10),
              const Text(
                'Fizoo is a premium clothing brand for men and women, '
                'delivering all over Pakistan. Hoodies, t-shirts, jackets, '
                'pants, kurti and more — quality fabric, honest prices, '
                'cash on delivery.',
                style: TextStyle(height: 1.6),
              ),
              const SizedBox(height: 22),
              Text('Contact', style: serif(24)),
              const SizedBox(height: 10),
              Text('Shop: ${s.shopAddress}\nTimings: ${s.shopTimings}\n'
                  'WhatsApp: +${s.whatsappNumber}\n'
                  'JazzCash: ${s.jazzCashNumber} (${s.jazzCashTitle})',
                  style: const TextStyle(height: 1.7)),
            ] else ...[
              Text('Return / Exchange Policy', style: serif(24)),
              const SizedBox(height: 14),
              const Text(
                '• Exchange is available within 7 days of delivery for size issues, '
                'if the item is unused and tags are attached.\n\n'
                '• Damaged or wrong items will be replaced free of cost — '
                'please share a photo on WhatsApp within 48 hours.\n\n'
                '• Sale items can be exchanged for size only.\n\n'
                '• Refunds for prepaid orders are sent back to the same '
                'JazzCash/bank account within 3 working days after we receive the item.\n\n'
                '• Cash on Delivery orders: please check your parcel at delivery time.',
                style: TextStyle(height: 1.6),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
