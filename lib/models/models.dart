// ===================== USER MODEL =====================
class User {
  final String id;
  final String name;
  final String email;
  final String role; // 'admin' or 'user'
  final String? token;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.token,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json, {String? token}) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      token: token ?? json['token'],
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'token': token,
      'createdAt': createdAt?.toIso8601String(),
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

  /// Star rarity based on price, like item tiers in a gacha game.
  int get rarity {
    if (price >= 250000) return 5;
    if (price >= 50000) return 4;
    return 3;
  }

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
  double get subtotal => totalPrice;
}

// ===================== ORDER MODELS =====================
class OrderItem {
  final String resourceId;
  final String name;
  final String type;
  final String image;
  final double price;
  final int quantity;
  final double subtotal;

  OrderItem({
    required this.resourceId,
    required this.name,
    required this.type,
    required this.image,
    required this.price,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      resourceId: json['resourceId']?.toString() ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      image: json['image'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
    );
  }
}

class OrderStatus {
  static const String pending = 'Pending';
  static const String processing = 'Processing';
  static const String completed = 'Completed';
  static const String cancelled = 'Cancelled';

  /// Next statuses an admin may choose.
  static List<String> nextOf(String status) {
    switch (status) {
      case pending:
        return [processing, cancelled];
      case processing:
        return [completed, cancelled];
      default:
        return const [];
    }
  }

  static String label(String status) {
    switch (status) {
      case pending:
        return 'Awaiting Confirmation';
      case processing:
        return 'Processing';
      case completed:
        return 'Completed';
      case cancelled:
        return 'Cancelled';
      default:
        return status;
    }
  }
}

class Order {
  final String id;
  final String userId;
  final String userName;
  final List<OrderItem> items;
  final double subtotal;
  final double tax;
  final double total;
  final String status;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.userId,
    required this.userName,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  int get itemCount => items.fold(0, (s, i) => s + i.quantity);

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      userName: json['userName'] ?? '',
      items: (json['items'] as List? ?? [])
          .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      status: json['status'] ?? OrderStatus.pending,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

// ===================== ADMIN STATS =====================
class AdminStats {
  final int totalResources;
  final int inStock;
  final int outOfStock;
  final int lowStock;
  final int totalUsers;
  final int totalOrders;
  final int pendingOrders;
  final double revenue;
  final double potentialRevenue;
  final List<({String name, int quantity})> topProducts;

  AdminStats({
    required this.totalResources,
    required this.inStock,
    required this.outOfStock,
    required this.lowStock,
    required this.totalUsers,
    required this.totalOrders,
    required this.pendingOrders,
    required this.revenue,
    required this.potentialRevenue,
    required this.topProducts,
  });

  factory AdminStats.fromJson(Map<String, dynamic> j) {
    int i(String k) => (j[k] as num?)?.toInt() ?? 0;
    return AdminStats(
      totalResources: i('totalResources'),
      inStock: i('inStock'),
      outOfStock: i('outOfStock'),
      lowStock: i('lowStock'),
      totalUsers: i('totalUsers'),
      totalOrders: i('totalOrders'),
      pendingOrders: i('pendingOrders'),
      revenue: (j['revenue'] as num?)?.toDouble() ?? 0,
      potentialRevenue: (j['potentialRevenue'] as num?)?.toDouble() ?? 0,
      topProducts: (j['topProducts'] as List? ?? [])
          .map(
            (e) => (
              name: (e['name'] ?? '').toString(),
              quantity: (e['quantity'] as num?)?.toInt() ?? 0,
            ),
          )
          .toList(),
    );
  }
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
