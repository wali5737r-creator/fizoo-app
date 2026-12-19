import '../../features/orders/models/order.dart';
import '../../features/products/models/product.dart';

/// Repository interfaces. The app currently runs on the local
/// implementation inside [AppStore] (seeded data + on-device storage).
/// When Muhammad creates the Fizoo Firebase project and adds
/// google-services.json, switch AppConstants.useFirebase to true and
/// use the Firebase implementations in firebase_repositories.dart —
/// screens do not change.
abstract class ProductRepository {
  Stream<List<Product>> watchProducts();
  Future<void> upsertProduct(Product product);
  Future<void> deleteProduct(String id);
}

abstract class OrderRepository {
  Stream<List<ShopOrder>> watchOrders({String? userEmail});
  Future<void> createOrder(ShopOrder order);
  Future<void> updateStatus(String orderId, String status);
}

abstract class SettingsRepository {
  Stream<ShopSettings> watchSettings();
  Future<void> updateSettings(ShopSettings settings);
}

/// Merchant (online card / JazzCash merchant) payment structure.
/// NOT live: requires Muhammad's merchant account keys. The checkout
/// shows this option as "coming soon" until keys are provided.
class MerchantPaymentService {
  final String? merchantId;
  final String? merchantKey;
  const MerchantPaymentService({this.merchantId, this.merchantKey});

  bool get isConfigured => merchantId != null && merchantKey != null;

  Future<bool> pay({required double amount, required String orderId}) async {
    if (!isConfigured) {
      throw StateError(
          'Merchant payment is not configured yet. Add merchant keys first.');
    }
    // TODO(Fizoo): call JazzCash / bank merchant API with signed request.
    throw UnimplementedError('Merchant API integration pending keys.');
  }
}
