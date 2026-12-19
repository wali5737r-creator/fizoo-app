import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/data/app_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/screens/auth_screens.dart';
import '../../cart/models/cart_item.dart';
import '../../orders/screens/orders_screen.dart';

/// Checkout as a slide-up bottom sheet (per design notes).
Future<void> showCheckoutSheet(BuildContext context, {Coupon? coupon}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => CheckoutSheet(coupon: coupon),
  );
}

class CheckoutSheet extends ConsumerStatefulWidget {
  final Coupon? coupon;
  const CheckoutSheet({super.key, this.coupon});
  @override
  ConsumerState<CheckoutSheet> createState() => _State();
}

class _State extends ConsumerState<CheckoutSheet> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _reference = TextEditingController();
  String _payment = 'Cash on Delivery';
  String? _screenshotPath;
  String? _error;
  bool _prefilled = false;

  @override
  void dispose() {
    _name.dispose(); _phone.dispose(); _address.dispose();
    _city.dispose(); _reference.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _screenshotPath = picked.path);
  }

  void _placeOrder() {
    final state = ref.read(appStoreProvider);
    if (state.currentUser == null) {
      setState(() => _error = 'Please login first to place an order.');
      return;
    }
    if (_name.text.trim().isEmpty ||
        _phone.text.trim().isEmpty ||
        _address.text.trim().isEmpty ||
        _city.text.trim().isEmpty) {
      setState(() => _error = 'Please fill name, mobile, address and city.');
      return;
    }
    if (_payment != 'Cash on Delivery' &&
        _reference.text.trim().isEmpty &&
        _screenshotPath == null) {
      setState(() => _error =
          'For JazzCash/Bank payment, add the transaction reference or payment screenshot.');
      return;
    }
    final order = ref.read(appStoreProvider.notifier).placeOrder(
          customerName: _name.text.trim(),
          phone: _phone.text.trim(),
          address: _address.text.trim(),
          city: _city.text.trim(),
          paymentMethod: _payment,
          paymentReference: _reference.text.trim(),
          paymentScreenshotPath: _screenshotPath ?? '',
          coupon: widget.coupon,
        );
    Navigator.pop(context); // close sheet
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrderPlacedScreen(orderId: order.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStoreProvider);
    final user = state.currentUser;
    if (!_prefilled && user != null) {
      _name.text = user.name;
      _phone.text = user.phone;
      if (user.addresses.isNotEmpty) _address.text = user.addresses.first;
      _prefilled = true;
    }
    final sub = Pricing.subtotal(state.cart);
    final disc = Pricing.discount(sub, widget.coupon);
    final del = Pricing.delivery(sub - disc, state.settings);
    final total = sub - disc + del;
    final s = state.settings;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 4, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Checkout', style: serif(28)),
            const SizedBox(height: 16),
            if (user == null) ...[
              const Text('Login to place your order.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AuthScreen())),
                child: const Text('Login / Sign Up'),
              ),
              const SizedBox(height: 16),
            ],
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Full name')),
            const SizedBox(height: 12),
            TextField(controller: _phone, keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile number')),
            const SizedBox(height: 12),
            TextField(controller: _address, maxLines: 2,
                decoration: const InputDecoration(labelText: 'Complete address')),
            const SizedBox(height: 12),
            TextField(controller: _city, decoration: const InputDecoration(labelText: 'City')),
            const SizedBox(height: 20),
            Text('Payment method', style: serif(20)),
            RadioGroup<String>(
              groupValue: _payment,
              onChanged: (v) => setState(() => _payment = v!),
              child: Column(children: [
            RadioListTile<String>(
              value: 'Cash on Delivery',
              title: const Text('Cash on Delivery'),
              subtitle: const Text('Pay when your parcel arrives.'),
            ),
            RadioListTile<String>(
              value: 'JazzCash (Manual)',
              title: const Text('JazzCash'),
              subtitle: Text('Send to ${s.jazzCashNumber} (${s.jazzCashTitle})'),
            ),
            RadioListTile<String>(
              value: 'Bank Transfer (Manual)',
              title: const Text('Bank Transfer'),
              subtitle: Text(
                  '${s.bankName} · ${s.bankAccountTitle} · ${s.bankAccountNumber}'),
            ),
              ]),
            ),
            const ListTile(
              leading: Icon(Icons.credit_card, color: AppColors.muted),
              title: Text('Card / Online Payment'),
              subtitle: Text('Coming soon — merchant account setup pending.'),
              trailing: Chip(label: Text('Soon')),
            ),
            if (_payment != 'Cash on Delivery') ...[
              const SizedBox(height: 8),
              TextField(
                controller: _reference,
                decoration: const InputDecoration(
                    labelText: 'Transaction reference / TID'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickScreenshot,
                icon: const Icon(Icons.upload_file),
                label: Text(_screenshotPath == null
                    ? 'Upload payment screenshot'
                    : 'Screenshot attached ✓'),
              ),
              if (_screenshotPath != null && !kIsWeb)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(File(_screenshotPath!), height: 140, fit: BoxFit.cover),
                  ),
                ),
            ],
            const SizedBox(height: 18),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Subtotal'), Text(rs(sub)),
            ]),
            if (disc > 0)
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Discount'), Text('- ${rs(disc)}'),
              ]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Delivery'), Text(del == 0 ? 'FREE' : rs(del)),
            ]),
            const Divider(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              Text(rs(total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            ]),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.maroon,
                  foregroundColor: AppColors.gold),
              onPressed: _placeOrder,
              child: Text('Place Order · ${rs(total)}'),
            ),
          ],
        ),
      ),
    );
  }
}

class OrderPlacedScreen extends ConsumerWidget {
  final String orderId;
  const OrderPlacedScreen({super.key, required this.orderId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, size: 84, color: Colors.green),
              const SizedBox(height: 18),
              Text('Order placed!', style: serif(30)),
              const SizedBox(height: 8),
              Text('Your order number is $orderId.\nWe will confirm it shortly.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 26),
              FilledButton(
                onPressed: () {
                  Navigator.popUntil(context, (r) => r.isFirst);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const OrdersScreen()));
                },
                child: const Text('View My Orders'),
              ),
              TextButton(
                onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                child: const Text('Continue shopping'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
