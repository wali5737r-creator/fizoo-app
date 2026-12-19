class Product {
  final String id;
  final String name;
  final String category; // e.g. Hoodies, Pants
  final String gender; // Men, Women, Unisex
  final double price;
  final double? salePrice;
  final List<String> images;
  final List<String> colors; // hex strings like #7C2D12
  final List<String> colorNames;
  final List<String> sizes;
  final int stock;
  final String description;
  final bool featured;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.gender,
    required this.price,
    this.salePrice,
    required this.images,
    required this.colors,
    required this.colorNames,
    required this.sizes,
    required this.stock,
    required this.description,
    this.featured = false,
  });

  double get effectivePrice => salePrice ?? price;
  bool get inStock => stock > 0;
  int get discountPercent =>
      salePrice == null ? 0 : ((price - salePrice!) / price * 100).round();

  Product copyWith({
    String? name, String? category, String? gender, double? price,
    double? salePrice, bool clearSale = false, List<String>? images,
    List<String>? colors, List<String>? colorNames, List<String>? sizes,
    int? stock, String? description, bool? featured,
  }) =>
      Product(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        gender: gender ?? this.gender,
        price: price ?? this.price,
        salePrice: clearSale ? null : (salePrice ?? this.salePrice),
        images: images ?? this.images,
        colors: colors ?? this.colors,
        colorNames: colorNames ?? this.colorNames,
        sizes: sizes ?? this.sizes,
        stock: stock ?? this.stock,
        description: description ?? this.description,
        featured: featured ?? this.featured,
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'category': category, 'gender': gender,
        'price': price, 'salePrice': salePrice, 'images': images,
        'colors': colors, 'colorNames': colorNames, 'sizes': sizes,
        'stock': stock, 'description': description, 'featured': featured,
      };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        name: j['name'] as String,
        category: j['category'] as String,
        gender: j['gender'] as String? ?? 'Unisex',
        price: (j['price'] as num).toDouble(),
        salePrice: (j['salePrice'] as num?)?.toDouble(),
        images: List<String>.from(j['images'] as List),
        colors: List<String>.from(j['colors'] as List),
        colorNames: List<String>.from(j['colorNames'] as List? ?? []),
        sizes: List<String>.from(j['sizes'] as List),
        stock: j['stock'] as int? ?? 0,
        description: j['description'] as String? ?? '',
        featured: j['featured'] as bool? ?? false,
      );
}

class Review {
  final String id;
  final String productId;
  final String userEmail;
  final String userName;
  final int stars;
  final String comment;
  final DateTime createdAt;
  const Review({
    required this.id, required this.productId, required this.userEmail,
    required this.userName, required this.stars, required this.comment,
    required this.createdAt,
  });
  Map<String, dynamic> toJson() => {
        'id': id, 'productId': productId, 'userEmail': userEmail,
        'userName': userName, 'stars': stars, 'comment': comment,
        'createdAt': createdAt.toIso8601String(),
      };
  factory Review.fromJson(Map<String, dynamic> j) => Review(
        id: j['id'] as String, productId: j['productId'] as String,
        userEmail: j['userEmail'] as String, userName: j['userName'] as String,
        stars: j['stars'] as int, comment: j['comment'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
