class CartItem {
  final String productId;
  final String name;
  final String image;
  final double unitPrice;
  final String colorName;
  final String size;
  final int quantity;
  const CartItem({
    required this.productId, required this.name, required this.image,
    required this.unitPrice, required this.colorName, required this.size,
    required this.quantity,
  });
  double get lineTotal => unitPrice * quantity;
  String get key => '$productId|$colorName|$size';
  CartItem copyWith({int? quantity}) => CartItem(
        productId: productId, name: name, image: image, unitPrice: unitPrice,
        colorName: colorName, size: size, quantity: quantity ?? this.quantity,
      );
  Map<String, dynamic> toJson() => {
        'productId': productId, 'name': name, 'image': image,
        'unitPrice': unitPrice, 'colorName': colorName, 'size': size,
        'quantity': quantity,
      };
  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
        productId: j['productId'] as String, name: j['name'] as String,
        image: j['image'] as String, unitPrice: (j['unitPrice'] as num).toDouble(),
        colorName: j['colorName'] as String, size: j['size'] as String,
        quantity: j['quantity'] as int,
      );
}

class Coupon {
  final String code;
  final int discountPercent;
  final bool active;
  final DateTime? expiry;
  const Coupon({required this.code, required this.discountPercent, this.active = true, this.expiry});
  bool get isValid => active && (expiry == null || expiry!.isAfter(DateTime.now()));
  Map<String, dynamic> toJson() => {
        'code': code, 'discountPercent': discountPercent, 'active': active,
        'expiry': expiry?.toIso8601String(),
      };
  factory Coupon.fromJson(Map<String, dynamic> j) => Coupon(
        code: j['code'] as String, discountPercent: j['discountPercent'] as int,
        active: j['active'] as bool? ?? true,
        expiry: j['expiry'] == null ? null : DateTime.parse(j['expiry'] as String),
      );
}
