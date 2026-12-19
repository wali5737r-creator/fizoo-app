import '../../cart/models/cart_item.dart';

class ShopOrder {
  final String id; // e.g. FZ-1001
  final String userEmail;
  final String customerName;
  final String phone;
  final String address;
  final String city;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final double delivery;
  final double total;
  final String paymentMethod; // Cash on Delivery / JazzCash (Manual) / Bank Transfer (Manual) / Card (Merchant)
  final String paymentReference;
  final String paymentScreenshotPath;
  final bool paymentVerified;
  final String status; // Pending/Confirmed/Shipped/Delivered/Cancelled
  final DateTime createdAt;

  const ShopOrder({
    required this.id, required this.userEmail, required this.customerName,
    required this.phone, required this.address, required this.city,
    required this.items, required this.subtotal, required this.discount,
    required this.delivery, required this.total, required this.paymentMethod,
    this.paymentReference = '', this.paymentScreenshotPath = '',
    this.paymentVerified = false, this.status = 'Pending',
    required this.createdAt,
  });

  ShopOrder copyWith({String? status, bool? paymentVerified}) => ShopOrder(
        id: id, userEmail: userEmail, customerName: customerName, phone: phone,
        address: address, city: city, items: items, subtotal: subtotal,
        discount: discount, delivery: delivery, total: total,
        paymentMethod: paymentMethod, paymentReference: paymentReference,
        paymentScreenshotPath: paymentScreenshotPath,
        paymentVerified: paymentVerified ?? this.paymentVerified,
        status: status ?? this.status, createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'userEmail': userEmail, 'customerName': customerName,
        'phone': phone, 'address': address, 'city': city,
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal, 'discount': discount, 'delivery': delivery,
        'total': total, 'paymentMethod': paymentMethod,
        'paymentReference': paymentReference,
        'paymentScreenshotPath': paymentScreenshotPath,
        'paymentVerified': paymentVerified, 'status': status,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ShopOrder.fromJson(Map<String, dynamic> j) => ShopOrder(
        id: j['id'] as String, userEmail: j['userEmail'] as String,
        customerName: j['customerName'] as String, phone: j['phone'] as String,
        address: j['address'] as String, city: j['city'] as String,
        items: (j['items'] as List)
            .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        subtotal: (j['subtotal'] as num).toDouble(),
        discount: (j['discount'] as num).toDouble(),
        delivery: (j['delivery'] as num).toDouble(),
        total: (j['total'] as num).toDouble(),
        paymentMethod: j['paymentMethod'] as String,
        paymentReference: j['paymentReference'] as String? ?? '',
        paymentScreenshotPath: j['paymentScreenshotPath'] as String? ?? '',
        paymentVerified: j['paymentVerified'] as bool? ?? false,
        status: j['status'] as String? ?? 'Pending',
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

class ShopNotification {
  final String id;
  final String userEmail; // '' = all admins
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
  const ShopNotification({
    required this.id, required this.userEmail, required this.title,
    required this.body, required this.createdAt, this.read = false,
  });
  ShopNotification copyWith({bool? read}) => ShopNotification(
        id: id, userEmail: userEmail, title: title, body: body,
        createdAt: createdAt, read: read ?? this.read,
      );
  Map<String, dynamic> toJson() => {
        'id': id, 'userEmail': userEmail, 'title': title, 'body': body,
        'createdAt': createdAt.toIso8601String(), 'read': read,
      };
  factory ShopNotification.fromJson(Map<String, dynamic> j) => ShopNotification(
        id: j['id'] as String, userEmail: j['userEmail'] as String? ?? '',
        title: j['title'] as String, body: j['body'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        read: j['read'] as bool? ?? false,
      );
}

class ShopSettings {
  final double deliveryCharges;
  final double freeDeliveryThreshold;
  final String jazzCashNumber;
  final String jazzCashTitle;
  final String bankName;
  final String bankAccountTitle;
  final String bankAccountNumber;
  final String whatsappNumber;
  final String shopAddress;
  final String shopTimings;
  final String marqueeText;
  const ShopSettings({
    this.deliveryCharges = 250,
    this.freeDeliveryThreshold = 5000,
    this.jazzCashNumber = '0300-0000000',
    this.jazzCashTitle = 'Fizoo (set in Admin > Settings)',
    this.bankName = 'Meezan Bank',
    this.bankAccountTitle = 'Fizoo (set in Admin > Settings)',
    this.bankAccountNumber = '0000-0000000000',
    this.whatsappNumber = '923000000000',
    this.shopAddress = 'Rahim Yar Khan, Punjab, Pakistan',
    this.shopTimings = 'Mon-Sat, 9am - 9pm',
    this.marqueeText =
        'Free delivery on orders over Rs. 5,000  •  New Collection is live  •  Cash on Delivery all over Pakistan  •  ',
  });
  ShopSettings copyWith({
    double? deliveryCharges, double? freeDeliveryThreshold,
    String? jazzCashNumber, String? jazzCashTitle, String? bankName,
    String? bankAccountTitle, String? bankAccountNumber,
    String? whatsappNumber, String? shopAddress, String? shopTimings,
    String? marqueeText,
  }) =>
      ShopSettings(
        deliveryCharges: deliveryCharges ?? this.deliveryCharges,
        freeDeliveryThreshold: freeDeliveryThreshold ?? this.freeDeliveryThreshold,
        jazzCashNumber: jazzCashNumber ?? this.jazzCashNumber,
        jazzCashTitle: jazzCashTitle ?? this.jazzCashTitle,
        bankName: bankName ?? this.bankName,
        bankAccountTitle: bankAccountTitle ?? this.bankAccountTitle,
        bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
        whatsappNumber: whatsappNumber ?? this.whatsappNumber,
        shopAddress: shopAddress ?? this.shopAddress,
        shopTimings: shopTimings ?? this.shopTimings,
        marqueeText: marqueeText ?? this.marqueeText,
      );
  Map<String, dynamic> toJson() => {
        'deliveryCharges': deliveryCharges,
        'freeDeliveryThreshold': freeDeliveryThreshold,
        'jazzCashNumber': jazzCashNumber, 'jazzCashTitle': jazzCashTitle,
        'bankName': bankName, 'bankAccountTitle': bankAccountTitle,
        'bankAccountNumber': bankAccountNumber,
        'whatsappNumber': whatsappNumber, 'shopAddress': shopAddress,
        'shopTimings': shopTimings, 'marqueeText': marqueeText,
      };
  factory ShopSettings.fromJson(Map<String, dynamic> j) => ShopSettings(
        deliveryCharges: (j['deliveryCharges'] as num?)?.toDouble() ?? 250,
        freeDeliveryThreshold: (j['freeDeliveryThreshold'] as num?)?.toDouble() ?? 5000,
        jazzCashNumber: j['jazzCashNumber'] as String? ?? '0300-0000000',
        jazzCashTitle: j['jazzCashTitle'] as String? ?? 'Fizoo',
        bankName: j['bankName'] as String? ?? 'Meezan Bank',
        bankAccountTitle: j['bankAccountTitle'] as String? ?? 'Fizoo',
        bankAccountNumber: j['bankAccountNumber'] as String? ?? '',
        whatsappNumber: j['whatsappNumber'] as String? ?? '923000000000',
        shopAddress: j['shopAddress'] as String? ?? 'Rahim Yar Khan, Punjab',
        shopTimings: j['shopTimings'] as String? ?? 'Mon-Sat, 9am - 9pm',
        marqueeText: j['marqueeText'] as String? ?? const ShopSettings().marqueeText,
      );
}
