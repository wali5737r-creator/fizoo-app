import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../features/orders/models/order.dart';
import '../../features/products/models/product.dart';
import 'repositories.dart';

/// Firebase implementations, ready to switch on once the Fizoo Firebase
/// project exists and google-services.json is added to android/app/.
/// Firestore collections: users, products, categories, orders, coupons,
/// reviews, settings, notifications (per SRS section 6).
class FirebaseProductRepository implements ProductRepository {
  final FirebaseFirestore _db;
  FirebaseProductRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  @override
  Stream<List<Product>> watchProducts() =>
      _db.collection('products').snapshots().map((s) => s.docs
          .map((d) => Product.fromJson({...d.data(), 'id': d.id}))
          .toList());

  @override
  Future<void> upsertProduct(Product product) =>
      _db.collection('products').doc(product.id).set(product.toJson());

  @override
  Future<void> deleteProduct(String id) =>
      _db.collection('products').doc(id).delete();
}

class FirebaseOrderRepository implements OrderRepository {
  final FirebaseFirestore _db;
  FirebaseOrderRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  @override
  Stream<List<ShopOrder>> watchOrders({String? userEmail}) {
    Query<Map<String, dynamic>> q =
        _db.collection('orders').orderBy('createdAt', descending: true);
    if (userEmail != null) q = q.where('userEmail', isEqualTo: userEmail);
    return q.snapshots().map((s) => s.docs
        .map((d) => ShopOrder.fromJson({...d.data(), 'id': d.id}))
        .toList());
  }

  @override
  Future<void> createOrder(ShopOrder order) =>
      _db.collection('orders').doc(order.id).set(order.toJson());

  @override
  Future<void> updateStatus(String orderId, String status) =>
      _db.collection('orders').doc(orderId).update({'status': status});
}

class FirebaseSettingsRepository implements SettingsRepository {
  final FirebaseFirestore _db;
  FirebaseSettingsRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  @override
  Stream<ShopSettings> watchSettings() =>
      _db.collection('settings').doc('shop').snapshots().map((d) =>
          d.data() == null
              ? const ShopSettings()
              : ShopSettings.fromJson(d.data()!));

  @override
  Future<void> updateSettings(ShopSettings settings) =>
      _db.collection('settings').doc('shop').set(settings.toJson());
}

/// Firebase Auth wrapper (email/password + forgot password).
class FirebaseAuthService {
  final FirebaseAuth _auth;
  FirebaseAuthService([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;

  Stream<User?> get authState => _auth.authStateChanges();

  Future<void> signUp(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<void> login(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> forgotPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> logout() => _auth.signOut();
}
