class AppConstants {
  static const appName = 'Fizoo';
  static const tagline = 'Premium clothing, delivered all over Pakistan';

  /// Set to true only after Muhammad adds google-services.json for the
  /// Fizoo Firebase project. Until then the app runs on the local
  /// repository implementation (seeded data, on-device persistence).
  static const useFirebase = false;

  static const sizes = ['S', 'M', 'L', 'XL'];
  static const orderStatuses = [
    'Pending',
    'Confirmed',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];
}

String rs(num amount) {
  final v = amount.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < v.length; i++) {
    if (i > 0 && (v.length - i) % 3 == 0) buf.write(',');
    buf.write(v[i]);
  }
  return 'Rs. $buf';
}
