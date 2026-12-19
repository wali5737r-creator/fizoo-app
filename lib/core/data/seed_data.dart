import '../../features/auth/models/app_user.dart';
import '../../features/cart/models/cart_item.dart';
import '../../features/products/models/product.dart';

String img(String id) =>
    'https://images.unsplash.com/$id?q=80&w=800&auto=format&fit=crop';

const seedCategories = [
  'Hoodies', 'T-Shirts', 'Jackets', 'Pants', 'Kurti', 'Shirts', 'Dresses',
];

List<AppUser> seedUsers() => const [
      AppUser(
        name: 'Muhammad (Admin)',
        email: 'admin@fizoo.pk',
        password: 'admin123',
        phone: '0300-0000000',
        isAdmin: true,
      ),
      AppUser(
        name: 'Demo Customer',
        email: 'customer@fizoo.pk',
        password: 'customer123',
        phone: '0301-1111111',
      ),
    ];

List<Coupon> seedCoupons() => [
      const Coupon(code: 'FIZOO10', discountPercent: 10),
      Coupon(
        code: 'WELCOME15',
        discountPercent: 15,
        expiry: DateTime.now().add(const Duration(days: 90)),
      ),
    ];

List<Product> seedProducts() => [
      Product(
        id: 'p1', name: 'Heather Hoodie', category: 'Hoodies', gender: 'Unisex',
        price: 5999, salePrice: 4999, featured: true,
        images: [img('photo-1556821840-3a63f95609a7'), img('photo-1578681994506-b8f463449011')],
        colors: const ['#CFD4D8', '#2447A8', '#1A1512'],
        colorNames: const ['Heather Grey', 'Cobalt Blue', 'Black'],
        sizes: const ['S', 'M', 'L', 'XL'], stock: 25,
        description:
            'Heavyweight 480gsm brushed fleece hoodie. Dropped shoulders, ribbed cuffs and hem, kangaroo pocket. Warm, soft and made to last.',
      ),
      Product(
        id: 'p2', name: 'Maroon Signature Hoodie', category: 'Hoodies', gender: 'Men',
        price: 6499, salePrice: 5499, featured: true,
        images: [img('photo-1578768079052-aa76e52ff62e'), img('photo-1564557287817-3785e38ec1f5')],
        colors: const ['#7C2D12', '#3A3A3A'],
        colorNames: const ['Maroon', 'Charcoal'],
        sizes: const ['S', 'M', 'L', 'XL'], stock: 18,
        description:
            'Fizoo signature maroon hoodie in premium fleece with gold embroidered logo. Perfect for winter evenings.',
      ),
      Product(
        id: 'p3', name: 'Classic White Tee', category: 'T-Shirts', gender: 'Men',
        price: 2499, salePrice: 1999, featured: true,
        images: [img('photo-1521572163474-6864f9cf17ab'), img('photo-1576566588028-4147f3842f27')],
        colors: const ['#FFFFFF', '#1A1512', '#7C2D12'],
        colorNames: const ['White', 'Black', 'Maroon'],
        sizes: const ['S', 'M', 'L', 'XL'], stock: 60,
        description:
            '100% combed cotton tee, 180gsm. Pre-shrunk, breathable and comfortable for daily wear.',
      ),
      Product(
        id: 'p4', name: 'Graphic Print Tee', category: 'T-Shirts', gender: 'Women',
        price: 2799,
        images: [img('photo-1583743814966-8936f5b7be1a')],
        colors: const ['#1A1512', '#C2185B'],
        colorNames: const ['Cream', 'Pink'],
        sizes: const ['S', 'M', 'L'], stock: 35,
        description: 'Soft cotton graphic tee with a relaxed fit.',
      ),
      Product(
        id: 'p5', name: 'Winter Puffer Jacket', category: 'Jackets', gender: 'Men',
        price: 11999, salePrice: 9499, featured: true,
        images: [img('photo-1591047139829-d91aecb6caea')],
        colors: const ['#1A1512', '#2447A8'],
        colorNames: const ['Black', 'Navy'],
        sizes: const ['M', 'L', 'XL'], stock: 12,
        description:
            'Water-resistant puffer jacket with warm quilted lining, zip pockets and adjustable hood.',
      ),
      Product(
        id: 'p6', name: 'Leather Biker Jacket', category: 'Jackets', gender: 'Men',
        price: 14999, salePrice: 12499,
        images: [img('photo-1551028719-00167b16eac5')],
        colors: const ['#5C1F0B'],
        colorNames: const ['Brown'],
        sizes: const ['M', 'L', 'XL'], stock: 8,
        description: 'Premium faux-leather biker jacket with quilted shoulders.',
      ),
      Product(
        id: 'p7', name: 'Slim Fit Jeans', category: 'Pants', gender: 'Men',
        price: 4499, salePrice: 3799, featured: true,
        images: [img('photo-1542272604-787c3835535d')],
        colors: const ['#2447A8', '#1A1512'],
        colorNames: const ['Blue', 'Black'],
        sizes: const ['S', 'M', 'L', 'XL'], stock: 40,
        description:
            'Stretchable slim-fit denim jeans. Comfortable all day, fade-resistant wash.',
      ),
      Product(
        id: 'p8', name: 'Baggy Cargo Pants', category: 'Pants', gender: 'Unisex',
        price: 4999, salePrice: 4299,
        images: [img('photo-1473966968600-fa801b869a1a')],
        colors: const ['#6B7C5E', '#3A3A3A'],
        colorNames: const ['Olive', 'Charcoal'],
        sizes: const ['S', 'M', 'L', 'XL'], stock: 22,
        description: 'Baggy cargo pants with six utility pockets and elastic cuffs.',
      ),
      Product(
        id: 'p9', name: 'Women Straight Trousers', category: 'Pants', gender: 'Women',
        price: 3999,
        images: [img('photo-1584865288642-42078afe6942')],
        colors: const ['#F6F1E7', '#1A1512'],
        colorNames: const ['Cream', 'Black'],
        sizes: const ['S', 'M', 'L'], stock: 28,
        description: 'Elegant straight-fit trousers for office and daily wear.',
      ),
      Product(
        id: 'p10', name: 'Embroidered Kurti', category: 'Kurti', gender: 'Women',
        price: 5499, salePrice: 4599, featured: true,
        images: [img('photo-1585487000160-6ebcfceb0d03')],
        colors: const ['#7C2D12', '#0F766E'],
        colorNames: const ['Maroon', 'Teal'],
        sizes: const ['S', 'M', 'L', 'XL'], stock: 20,
        description:
            'Beautiful embroidered kurti in premium lawn fabric with delicate neckline work.',
      ),
      Product(
        id: 'p11', name: 'Summer Lawn Kurti', category: 'Kurti', gender: 'Women',
        price: 4299, salePrice: 3599,
        images: [img('photo-1597983073493-88cd35cf93b0')],
        colors: const ['#FDE68A', '#C2185B'],
        colorNames: const ['Yellow', 'Pink'],
        sizes: const ['S', 'M', 'L'], stock: 30,
        description: 'Light and breathable summer lawn kurti with floral print.',
      ),
      Product(
        id: 'p12', name: 'Oxford Formal Shirt', category: 'Shirts', gender: 'Men',
        price: 3999, salePrice: 3299,
        images: [img('photo-1596755094514-f87e34085b2c')],
        colors: const ['#FFFFFF', '#A8C3E8'],
        colorNames: const ['White', 'Sky Blue'],
        sizes: const ['S', 'M', 'L', 'XL'], stock: 45,
        description: 'Wrinkle-resistant oxford shirt, perfect for office and events.',
      ),
      Product(
        id: 'p13', name: 'Check Casual Shirt', category: 'Shirts', gender: 'Men',
        price: 3499,
        images: [img('photo-1621072156002-e2fccdc0b176')],
        colors: const ['#7C2D12', '#2447A8'],
        colorNames: const ['Maroon Check', 'Blue Check'],
        sizes: const ['M', 'L', 'XL'], stock: 26,
        description: 'Casual check shirt in soft cotton flannel.',
      ),
      Product(
        id: 'p14', name: 'Floral Summer Dress', category: 'Dresses', gender: 'Women',
        price: 6999, salePrice: 5799, featured: true,
        images: [img('photo-1572804013309-59a88b7e92f1')],
        colors: const ['#C2185B', '#F6F1E7'],
        colorNames: const ['Rose', 'Cream'],
        sizes: const ['S', 'M', 'L'], stock: 15,
        description: 'Flowy floral summer dress with comfortable lining.',
      ),
      Product(
        id: 'p15', name: 'Crewneck Sweatshirt', category: 'Hoodies', gender: 'Women',
        price: 4499, salePrice: 3899,
        images: [img('photo-1620799140408-edc6dcb6d633')],
        colors: const ['#E8DCC8', '#6B7C5E'],
        colorNames: const ['Sand', 'Sage'],
        sizes: const ['S', 'M', 'L', 'XL'], stock: 33,
        description: 'Cozy crewneck sweatshirt in brushed fleece.',
      ),
      Product(
        id: 'p16', name: 'Denim Trucker Jacket', category: 'Jackets', gender: 'Women',
        price: 7999, salePrice: 6799,
        images: [img('photo-1475178626620-a4d074967452')],
        colors: const ['#2447A8'],
        colorNames: const ['Denim Blue'],
        sizes: const ['S', 'M', 'L'], stock: 0,
        description: 'Classic denim trucker jacket. Restocking soon.',
      ),
    ];

List<Review> seedReviews() => [
      Review(
        id: 'r1', productId: 'p1', userEmail: 'customer@fizoo.pk',
        userName: 'Demo Customer', stars: 5,
        comment: 'Quality bohat achi hai, fleece soft hai aur size perfect aya.',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Review(
        id: 'r2', productId: 'p1', userEmail: 'ali@example.com',
        userName: 'Ali Raza', stars: 4,
        comment: 'Warm hoodie, delivery 3 din me mil gayi. Recommended.',
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
      ),
      Review(
        id: 'r3', productId: 'p7', userEmail: 'customer@fizoo.pk',
        userName: 'Demo Customer', stars: 5,
        comment: 'Jeans ki fitting zabardast hai.',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
