import 'dart:convert';

import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/models/app_user.dart';
import '../../features/cart/models/cart_item.dart';
import '../../features/orders/models/order.dart';
import '../../features/products/models/product.dart';
import 'seed_data.dart';

/// Pure pricing helpers (unit-tested).
class Pricing {
  static double subtotal(List<CartItem> items) =>
      items.fold(0.0, (s, i) => s + i.lineTotal);

  static double discount(double subtotal, Coupon? coupon) =>
      coupon == null || !coupon.isValid
          ? 0
          : subtotal * coupon.discountPercent / 100;

  static double delivery(double subtotalAfterDiscount, ShopSettings s) =>
      subtotalAfterDiscount >= s.freeDeliveryThreshold ? 0 : s.deliveryCharges;

  static double total(List<CartItem> items, Coupon? coupon, ShopSettings s) {
    final sub = subtotal(items);
    final disc = discount(sub, coupon);
    return sub - disc + delivery(sub - disc, s);
  }
}

class AppState {
  final List<AppUser> users;
  final List<Product> products;
  final List<String> categories;
  final List<ShopOrder> orders;
  final List<Coupon> coupons;
  final List<Review> reviews;
  final List<ShopNotification> notifications;
  final ShopSettings settings;
  final String? sessionEmail;
  final List<CartItem> cart;
  final Set<String> wishlist;
  final List<String> newsletterEmails;
  final bool darkMode;
  final int orderCounter;

  const AppState({
    required this.users, required this.products, required this.categories,
    required this.orders, required this.coupons, required this.reviews,
    required this.notifications, required this.settings, this.sessionEmail,
    required this.cart, required this.wishlist, required this.newsletterEmails,
    this.darkMode = false, this.orderCounter = 1000,
  });

  AppUser? get currentUser {
    for (final u in users) {
      if (u.email == sessionEmail) return u;
    }
    return null;
  }

  int get cartCount => cart.fold(0, (s, i) => s + i.quantity);

  AppState copyWith({
    List<AppUser>? users, List<Product>? products, List<String>? categories,
    List<ShopOrder>? orders, List<Coupon>? coupons, List<Review>? reviews,
    List<ShopNotification>? notifications, ShopSettings? settings,
    String? sessionEmail, bool clearSession = false, List<CartItem>? cart,
    Set<String>? wishlist, List<String>? newsletterEmails, bool? darkMode,
    int? orderCounter,
  }) =>
      AppState(
        users: users ?? this.users,
        products: products ?? this.products,
        categories: categories ?? this.categories,
        orders: orders ?? this.orders,
        coupons: coupons ?? this.coupons,
        reviews: reviews ?? this.reviews,
        notifications: notifications ?? this.notifications,
        settings: settings ?? this.settings,
        sessionEmail: clearSession ? null : (sessionEmail ?? this.sessionEmail),
        cart: cart ?? this.cart,
        wishlist: wishlist ?? this.wishlist,
        newsletterEmails: newsletterEmails ?? this.newsletterEmails,
        darkMode: darkMode ?? this.darkMode,
        orderCounter: orderCounter ?? this.orderCounter,
      );

  Map<String, dynamic> toJson() => {
        'users': users.map((e) => e.toJson()).toList(),
        'products': products.map((e) => e.toJson()).toList(),
        'categories': categories,
        'orders': orders.map((e) => e.toJson()).toList(),
        'coupons': coupons.map((e) => e.toJson()).toList(),
        'reviews': reviews.map((e) => e.toJson()).toList(),
        'notifications': notifications.map((e) => e.toJson()).toList(),
        'settings': settings.toJson(),
        'sessionEmail': sessionEmail,
        'cart': cart.map((e) => e.toJson()).toList(),
        'wishlist': wishlist.toList(),
        'newsletterEmails': newsletterEmails,
        'darkMode': darkMode,
        'orderCounter': orderCounter,
      };

  factory AppState.fromJson(Map<String, dynamic> j) => AppState(
        users: (j['users'] as List)
            .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        products: (j['products'] as List)
            .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        categories: List<String>.from(j['categories'] as List),
        orders: (j['orders'] as List)
            .map((e) => ShopOrder.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        coupons: (j['coupons'] as List)
            .map((e) => Coupon.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        reviews: (j['reviews'] as List)
            .map((e) => Review.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        notifications: (j['notifications'] as List)
            .map((e) =>
                ShopNotification.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        settings: ShopSettings.fromJson(
            Map<String, dynamic>.from(j['settings'] as Map)),
        sessionEmail: j['sessionEmail'] as String?,
        cart: (j['cart'] as List)
            .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        wishlist: Set<String>.from(j['wishlist'] as List),
        newsletterEmails: List<String>.from(j['newsletterEmails'] as List),
        darkMode: j['darkMode'] as bool? ?? false,
        orderCounter: j['orderCounter'] as int? ?? 1000,
      );

  factory AppState.seed() => AppState(
        users: seedUsers(),
        products: seedProducts(),
        categories: List.of(seedCategories),
        orders: const [],
        coupons: seedCoupons(),
        reviews: seedReviews(),
        notifications: const [],
        settings: const ShopSettings(),
        cart: const [],
        wishlist: const {},
        newsletterEmails: const [],
      );
}

/// Central store. Screens talk to repositories/providers, never to
/// SharedPreferences or Firebase directly.
class AppStore extends StateNotifier<AppState> {
  AppStore() : super(AppState.seed()) {
    _load();
  }

  static const _key = 'fizoo_state_v1';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        state = AppState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // corrupted cache -> keep seed
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(state.toJson()));
  }

  void _set(AppState s) {
    state = s;
    _save();
  }

  // ---- Auth ----
  String? signUp(String name, String email, String password, String phone) {
    email = email.trim().toLowerCase();
    if (state.users.any((u) => u.email == email)) {
      return 'Account already exists. Please login.';
    }
    final user = AppUser(name: name, email: email, password: password, phone: phone);
    _set(state.copyWith(users: [...state.users, user], sessionEmail: email));
    return null;
  }

  String? login(String email, String password) {
    email = email.trim().toLowerCase();
    final matches = state.users.where((u) => u.email == email);
    if (matches.isEmpty) return 'No account found with this email.';
    if (matches.first.password != password) return 'Wrong password.';
    _set(state.copyWith(sessionEmail: email));
    return null;
  }

  void logout() => _set(state.copyWith(clearSession: true));

  String? forgotPassword(String email) {
    email = email.trim().toLowerCase();
    if (!state.users.any((u) => u.email == email)) {
      return 'No account found with this email.';
    }
    return null; // local mode: UI explains reset link would be emailed via Firebase
  }

  void updateProfile({String? name, String? phone}) {
    final me = state.currentUser;
    if (me == null) return;
    _set(state.copyWith(
      users: state.users
          .map((u) => u.email == me.email ? u.copyWith(name: name, phone: phone) : u)
          .toList(),
    ));
  }

  void addAddress(String address) {
    final me = state.currentUser;
    if (me == null || address.trim().isEmpty) return;
    _set(state.copyWith(
      users: state.users
          .map((u) => u.email == me.email
              ? u.copyWith(addresses: [...u.addresses, address.trim()])
              : u)
          .toList(),
    ));
  }

  void removeAddress(String address) {
    final me = state.currentUser;
    if (me == null) return;
    _set(state.copyWith(
      users: state.users
          .map((u) => u.email == me.email
              ? u.copyWith(
                  addresses: u.addresses.where((a) => a != address).toList())
              : u)
          .toList(),
    ));
  }

  void setAdmin(String email, bool isAdmin) {
    _set(state.copyWith(
      users: state.users
          .map((u) => u.email == email ? u.copyWith(isAdmin: isAdmin) : u)
          .toList(),
    ));
  }

  // ---- Cart / wishlist ----
  void addToCart(CartItem item) {
    final cart = [...state.cart];
    final i = cart.indexWhere((c) => c.key == item.key);
    if (i >= 0) {
      cart[i] = cart[i].copyWith(quantity: cart[i].quantity + item.quantity);
    } else {
      cart.add(item);
    }
    _set(state.copyWith(cart: cart));
  }

  void setCartQuantity(String key, int qty) {
    final cart = qty <= 0
        ? state.cart.where((c) => c.key != key).toList()
        : state.cart
            .map((c) => c.key == key ? c.copyWith(quantity: qty) : c)
            .toList();
    _set(state.copyWith(cart: cart));
  }

  void clearCart() => _set(state.copyWith(cart: const []));

  void toggleWishlist(String productId) {
    final w = {...state.wishlist};
    w.contains(productId) ? w.remove(productId) : w.add(productId);
    _set(state.copyWith(wishlist: w));
  }

  Coupon? findCoupon(String code) {
    final matches =
        state.coupons.where((c) => c.code.toUpperCase() == code.trim().toUpperCase());
    return matches.isEmpty ? null : matches.first;
  }

  // ---- Orders ----
  ShopOrder placeOrder({
    required String customerName, required String phone,
    required String address, required String city,
    required String paymentMethod, String paymentReference = '',
    String paymentScreenshotPath = '', Coupon? coupon,
  }) {
    final sub = Pricing.subtotal(state.cart);
    final disc = Pricing.discount(sub, coupon);
    final del = Pricing.delivery(sub - disc, state.settings);
    final counter = state.orderCounter + 1;
    final order = ShopOrder(
      id: 'FZ-$counter',
      userEmail: state.sessionEmail ?? 'guest@fizoo.pk',
      customerName: customerName, phone: phone, address: address, city: city,
      items: List.of(state.cart), subtotal: sub, discount: disc,
      delivery: del, total: sub - disc + del,
      paymentMethod: paymentMethod, paymentReference: paymentReference,
      paymentScreenshotPath: paymentScreenshotPath,
      createdAt: DateTime.now(),
    );
    // reduce stock
    final products = state.products.map((p) {
      final bought = order.items
          .where((i) => i.productId == p.id)
          .fold(0, (s, i) => s + i.quantity);
      return bought == 0 ? p : p.copyWith(stock: (p.stock - bought).clamp(0, 99999));
    }).toList();
    _set(state.copyWith(
      orders: [order, ...state.orders],
      products: products,
      cart: const [],
      orderCounter: counter,
      notifications: [
        ShopNotification(
          id: 'n${DateTime.now().millisecondsSinceEpoch}',
          userEmail: order.userEmail,
          title: 'Order placed ${order.id}',
          body: 'Your order is Pending. We will confirm it soon.',
          createdAt: DateTime.now(),
        ),
        ShopNotification(
          id: 'na${DateTime.now().millisecondsSinceEpoch}',
          userEmail: '',
          title: 'New order ${order.id}',
          body: '${order.customerName} placed an order of ${order.total.round()} PKR.',
          createdAt: DateTime.now(),
        ),
        ...state.notifications,
      ],
    ));
    return order;
  }

  void setOrderStatus(String orderId, String status) {
    ShopOrder? changed;
    final orders = state.orders.map((o) {
      if (o.id == orderId) {
        changed = o.copyWith(status: status);
        return changed!;
      }
      return o;
    }).toList();
    _set(state.copyWith(
      orders: orders,
      notifications: changed == null
          ? state.notifications
          : [
              ShopNotification(
                id: 'n${DateTime.now().millisecondsSinceEpoch}',
                userEmail: changed!.userEmail,
                title: 'Order ${changed!.id} $status',
                body: 'Your order status is now $status.',
                createdAt: DateTime.now(),
              ),
              ...state.notifications,
            ],
    ));
  }

  void verifyPayment(String orderId) {
    _set(state.copyWith(
      orders: state.orders
          .map((o) => o.id == orderId ? o.copyWith(paymentVerified: true) : o)
          .toList(),
    ));
  }

  // ---- Reviews / newsletter / settings ----
  void addReview(Review r) => _set(state.copyWith(reviews: [r, ...state.reviews]));
  void deleteReview(String id) =>
      _set(state.copyWith(reviews: state.reviews.where((r) => r.id != id).toList()));

  void subscribeNewsletter(String email) {
    if (state.newsletterEmails.contains(email)) return;
    _set(state.copyWith(newsletterEmails: [...state.newsletterEmails, email]));
  }

  void updateSettings(ShopSettings s) => _set(state.copyWith(settings: s));
  void setDarkMode(bool v) => _set(state.copyWith(darkMode: v));

  void markNotificationsRead() {
    final me = state.sessionEmail;
    _set(state.copyWith(
      notifications: state.notifications
          .map((n) => (n.userEmail == me || n.userEmail == '')
              ? n.copyWith(read: true)
              : n)
          .toList(),
    ));
  }

  // ---- Admin CRUD ----
  void upsertProduct(Product p) {
    final exists = state.products.any((e) => e.id == p.id);
    _set(state.copyWith(
      products: exists
          ? state.products.map((e) => e.id == p.id ? p : e).toList()
          : [p, ...state.products],
    ));
  }

  void deleteProduct(String id) => _set(
      state.copyWith(products: state.products.where((p) => p.id != id).toList()));

  void addCategory(String name) {
    if (state.categories.contains(name)) return;
    _set(state.copyWith(categories: [...state.categories, name]));
  }

  void deleteCategory(String name) => _set(state.copyWith(
      categories: state.categories.where((c) => c != name).toList()));

  void upsertCoupon(Coupon c) {
    final exists = state.coupons.any((e) => e.code == c.code);
    _set(state.copyWith(
      coupons: exists
          ? state.coupons.map((e) => e.code == c.code ? c : e).toList()
          : [c, ...state.coupons],
    ));
  }

  void deleteCoupon(String code) => _set(
      state.copyWith(coupons: state.coupons.where((c) => c.code != code).toList()));
}

final appStoreProvider =
    StateNotifierProvider<AppStore, AppState>((ref) => AppStore());
