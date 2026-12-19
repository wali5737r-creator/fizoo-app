import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fizoo/core/data/app_store.dart';
import 'package:fizoo/core/data/seed_data.dart';
import 'package:fizoo/features/cart/models/cart_item.dart';
import 'package:fizoo/features/orders/models/order.dart';
import 'package:fizoo/features/products/models/product.dart';

CartItem item(double price, int qty) => CartItem(
      productId: 'p1', name: 'Test', image: '', unitPrice: price,
      colorName: 'Black', size: 'M', quantity: qty,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  group('Pricing', () {
    test('subtotal sums line totals', () {
      expect(Pricing.subtotal([item(1000, 2), item(500, 1)]), 2500);
      expect(Pricing.subtotal([]), 0);
    });

    test('coupon discount applies percent', () {
      const coupon = Coupon(code: 'FIZOO10', discountPercent: 10);
      expect(Pricing.discount(5000, coupon), 500);
      expect(Pricing.discount(5000, null), 0);
    });

    test('expired coupon gives no discount', () {
      final expired = Coupon(
        code: 'OLD', discountPercent: 50,
        expiry: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(expired.isValid, isFalse);
      expect(Pricing.discount(5000, expired), 0);
    });

    test('delivery charges below threshold, free above', () {
      const s = ShopSettings(deliveryCharges: 250, freeDeliveryThreshold: 5000);
      expect(Pricing.delivery(4999, s), 250);
      expect(Pricing.delivery(5000, s), 0);
      expect(Pricing.delivery(9000, s), 0);
    });

    test('total = subtotal - discount + delivery', () {
      const s = ShopSettings(deliveryCharges: 250, freeDeliveryThreshold: 5000);
      const coupon = Coupon(code: 'FIZOO10', discountPercent: 10);
      // 2 x 2000 = 4000, -10% = 3600, +250 delivery = 3850
      expect(Pricing.total([item(2000, 2)], coupon, s), 3850);
      // 3 x 2000 = 6000, no coupon, free delivery
      expect(Pricing.total([item(2000, 3)], null, s), 6000);
    });
  });

  group('Models', () {
    test('product sale price and discount percent', () {
      const p = Product(
        id: 'x', name: 'Hoodie', category: 'Hoodies', gender: 'Men',
        price: 6000, salePrice: 4500, images: ['a'], colors: ['#000000'],
        colorNames: ['Black'], sizes: ['M'], stock: 5, description: '',
      );
      expect(p.effectivePrice, 4500);
      expect(p.discountPercent, 25);
      expect(p.inStock, isTrue);
    });

    test('product json round trip', () {
      final p = seedProducts().first;
      final back = Product.fromJson(p.toJson());
      expect(back.id, p.id);
      expect(back.name, p.name);
      expect(back.effectivePrice, p.effectivePrice);
      expect(back.images, p.images);
    });

    test('order json round trip', () {
      final o = ShopOrder(
        id: 'FZ-1001', userEmail: 'a@b.pk', customerName: 'Ali',
        phone: '0300', address: 'Street 1', city: 'RYK',
        items: [item(1000, 2)], subtotal: 2000, discount: 0,
        delivery: 250, total: 2250, paymentMethod: 'Cash on Delivery',
        createdAt: DateTime(2026, 12, 19),
      );
      final back = ShopOrder.fromJson(o.toJson());
      expect(back.id, 'FZ-1001');
      expect(back.total, 2250);
      expect(back.items.single.quantity, 2);
      expect(back.status, 'Pending');
    });

    test('seed data has 12+ products across categories incl. pants', () {
      final products = seedProducts();
      expect(products.length, greaterThanOrEqualTo(12));
      final cats = products.map((p) => p.category).toSet();
      expect(cats, containsAll(['Hoodies', 'Pants', 'Kurti', 'Jackets']));
      expect(products.any((p) => p.gender == 'Women'), isTrue);
      expect(products.any((p) => p.gender == 'Men'), isTrue);
    });
  });

  group('AppStore logic', () {
    test('signup, login, wrong password', () {
      final store = AppStore();
      expect(store.login('admin@fizoo.pk', 'wrong'), isNotNull);
      expect(store.login('admin@fizoo.pk', 'admin123'), isNull);
      expect(store.state.currentUser?.isAdmin, isTrue);
      store.logout();
      expect(store.state.currentUser, isNull);
      expect(store.signUp('Test', 'test@fizoo.pk', 'secret1', '0300'), isNull);
      expect(store.signUp('Test', 'test@fizoo.pk', 'secret1', '0300'), isNotNull);
    });

    test('cart add merges same product/color/size', () {
      final store = AppStore();
      store.addToCart(item(1000, 1));
      store.addToCart(item(1000, 2));
      expect(store.state.cart.length, 1);
      expect(store.state.cartCount, 3);
      store.setCartQuantity(store.state.cart.first.key, 0);
      expect(store.state.cart, isEmpty);
    });

    test('place order clears cart, reduces stock, notifies', () {
      final store = AppStore();
      store.login('customer@fizoo.pk', 'customer123');
      final product = store.state.products.first;
      store.addToCart(CartItem(
        productId: product.id, name: product.name, image: product.images.first,
        unitPrice: product.effectivePrice, colorName: 'Grey', size: 'M',
        quantity: 2,
      ));
      final order = store.placeOrder(
        customerName: 'Demo', phone: '0301', address: 'Addr', city: 'RYK',
        paymentMethod: 'Cash on Delivery',
      );
      expect(order.id, startsWith('FZ-'));
      expect(order.status, 'Pending');
      expect(store.state.cart, isEmpty);
      expect(
        store.state.products.firstWhere((p) => p.id == product.id).stock,
        product.stock - 2,
      );
      expect(store.state.notifications, isNotEmpty);
      store.setOrderStatus(order.id, 'Confirmed');
      expect(store.state.orders.first.status, 'Confirmed');
    });

    test('coupon lookup is case-insensitive', () {
      final store = AppStore();
      expect(store.findCoupon('fizoo10')?.discountPercent, 10);
      expect(store.findCoupon('nope'), isNull);
    });
  });
}
