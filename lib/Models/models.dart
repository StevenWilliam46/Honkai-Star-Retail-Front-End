// ===================== USER MODEL =====================
class User {
  final String id;
  final String name;
  final String email;
  final String role; // 'admin' or 'user'
  final String? token;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'token': token,
    };
  }

  bool get isAdmin => role == 'admin';
}

// ===================== RESOURCE MODEL =====================
class Resource {
  final String id;
  final String name;
  final String type;
  final String description;
  int stock;
  final String image;
  final double price;

  Resource({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.stock,
    required this.image,
    required this.price,
  });

  factory Resource.fromJson(Map<String, dynamic> json) {
    return Resource(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      description: json['description'] ?? '',
      stock: int.tryParse(json['stock']?.toString() ?? '0') ?? 0,
      image: json['image'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'description': description,
      'stock': stock,
      'image': image,
      'price': price,
    };
  }

  Resource copyWith({
    String? id,
    String? name,
    String? type,
    String? description,
    int? stock,
    String? image,
    double? price,
  }) {
    return Resource(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      description: description ?? this.description,
      stock: stock ?? this.stock,
      image: image ?? this.image,
      price: price ?? this.price,
    );
  }
}

// ===================== CART ITEM MODEL =====================
class CartItem {
  final Resource resource;
  int quantity;

  CartItem({required this.resource, this.quantity = 1});

  double get totalPrice => resource.price * quantity;
}

// ===================== RESOURCE TYPES =====================
class ResourceType {
  static const String lightCone = 'Light Cone';
  static const String stellarJade = 'Stellar Jade';
  static const String trailblazePower = 'Trailblaze Power';
  static const String relics = 'Relics';
  static const String credits = 'Credits';
  static const String honkaiStarRail = 'Honkai Star Rail Pass';

  static List<String> all = [
    lightCone,
    stellarJade,
    trailblazePower,
    relics,
    credits,
    honkaiStarRail,
  ];

  static List<String> get allTypes => all;
}
