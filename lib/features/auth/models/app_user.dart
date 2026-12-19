class AppUser {
  final String name;
  final String email;
  final String password; // local/demo mode only; Firebase Auth replaces this
  final String phone;
  final bool isAdmin;
  final List<String> addresses;
  const AppUser({
    required this.name, required this.email, required this.password,
    this.phone = '', this.isAdmin = false, this.addresses = const [],
  });
  AppUser copyWith({String? name, String? phone, bool? isAdmin, List<String>? addresses}) =>
      AppUser(
        name: name ?? this.name, email: email, password: password,
        phone: phone ?? this.phone, isAdmin: isAdmin ?? this.isAdmin,
        addresses: addresses ?? this.addresses,
      );
  Map<String, dynamic> toJson() => {
        'name': name, 'email': email, 'password': password, 'phone': phone,
        'isAdmin': isAdmin, 'addresses': addresses,
      };
  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        name: j['name'] as String, email: j['email'] as String,
        password: j['password'] as String? ?? '', phone: j['phone'] as String? ?? '',
        isAdmin: j['isAdmin'] as bool? ?? false,
        addresses: List<String>.from(j['addresses'] as List? ?? []),
      );
}
