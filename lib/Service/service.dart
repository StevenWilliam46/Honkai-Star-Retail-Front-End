import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

// ===================== AUTH SERVICE =====================
class AuthService extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  // Mock users (in real app, this connects to backend)
  final List<Map<String, dynamic>> _mockUsers = [
    {
      'id': '1',
      'name': 'Trailblazer Admin',
      'email': 'admin@honkai.com',
      'password': 'Admin123!',
      'role': 'admin',
    },
    {
      'id': '2',
      'name': 'Dr. Ratio',
      'email': 'user@honkai.com',
      'password': 'User1234!',
      'role': 'user',
    },
  ];

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('current_user');
    if (userJson != null) {
      _currentUser = User.fromJson(json.decode(userJson));
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800)); // simulate network

    // Validate inputs
    if (email.isEmpty || password.isEmpty) {
      _error = 'Email and password cannot be empty';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _error = 'Invalid email format';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    final userMap = _mockUsers.firstWhere(
      (u) => u['email'] == email && u['password'] == password,
      orElse: () => {},
    );

    if (userMap.isEmpty) {
      _error = 'Invalid email or password';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    final user = User(
      id: userMap['id'],
      name: userMap['name'],
      email: userMap['email'],
      role: userMap['role'],
      token: 'bearer_${userMap['id']}_${DateTime.now().millisecondsSinceEpoch}',
    );

    _currentUser = user;
    _isLoading = false;

    // Persist user
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', json.encode(user.toJson()));

    notifyListeners();
    return null;
  }

  Future<String?> register(String name, String email, String password, String confirmPassword) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    // Validations
    if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _error = 'All fields are required';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    if (name.length < 3) {
      _error = 'Name must be at least 3 characters';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _error = 'Invalid email format';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    if (password.length < 8) {
      _error = 'Password must be at least 8 characters';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    if (!RegExp(r'^(?=.*[A-Z])(?=.*[0-9])').hasMatch(password)) {
      _error = 'Password must contain uppercase letter and number';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    if (password != confirmPassword) {
      _error = 'Passwords do not match';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    final exists = _mockUsers.any((u) => u['email'] == email);
    if (exists) {
      _error = 'Email already registered';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    // Add to mock users
    final newId = (_mockUsers.length + 1).toString();
    _mockUsers.add({
      'id': newId,
      'name': name,
      'email': email,
      'password': password,
      'role': 'user',
    });

    final user = User(
      id: newId,
      name: name,
      email: email,
      role: 'user',
      token: 'bearer_${newId}_${DateTime.now().millisecondsSinceEpoch}',
    );

    _currentUser = user;
    _isLoading = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', json.encode(user.toJson()));

    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    notifyListeners();
  }
}

// ===================== RESOURCE SERVICE =====================
class ResourceService extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  // Mock resources data
  final List<Resource> _resources = [
    Resource(
      id: '1',
      name: 'Void Ranger Light Cone',
      type: 'Light Cone',
      description: 'A powerful light cone that enhances the Trailblazer\'s hunt path abilities. Grants ATK boost and follow-up attack.',
      stock: 15,
      image: 'https://picsum.photos/seed/lc1/400/300',
      price: 299000,
    ),
    Resource(
      id: '2',
      name: 'Stellar Jade Pack (160)',
      type: 'Stellar Jade',
      description: 'Premium currency used for Warp pulls. Each pack contains 160 Stellar Jade - enough for one Warp.',
      stock: 999,
      image: 'https://picsum.photos/seed/sj1/400/300',
      price: 29900,
    ),
    Resource(
      id: '3',
      name: 'Trailblaze Power Refill',
      type: 'Trailblaze Power',
      description: 'Instantly refills 60 Trailblaze Power for completing daily missions and challenges.',
      stock: 50,
      image: 'https://picsum.photos/seed/tp1/400/300',
      price: 19900,
    ),
    Resource(
      id: '4',
      name: 'Cavern of Corrosion Relic Set',
      type: 'Relics',
      description: 'Rare relic set from the Cavern of Corrosion. Enhances character stats significantly.',
      stock: 8,
      image: 'https://picsum.photos/seed/relic1/400/300',
      price: 149000,
    ),
    Resource(
      id: '5',
      name: 'Star Rail Credits (10,000)',
      type: 'Credits',
      description: 'In-game credits used for upgrading and ascending characters and light cones.',
      stock: 500,
      image: 'https://picsum.photos/seed/creds1/400/300',
      price: 9900,
    ),
    Resource(
      id: '6',
      name: 'Honkai Star Rail Pass x10',
      type: 'Honkai Star Rail Pass',
      description: 'Ten guaranteed Warp passes for the standard banner. Includes rate-up chance.',
      stock: 100,
      image: 'https://picsum.photos/seed/pass1/400/300',
      price: 299000,
    ),
    Resource(
      id: '7',
      name: 'Blade of Eon Light Cone',
      type: 'Light Cone',
      description: 'Legendary 5-star Light Cone for Destruction path users. Massive damage multiplier.',
      stock: 3,
      image: 'https://picsum.photos/seed/lc2/400/300',
      price: 599000,
    ),
    Resource(
      id: '8',
      name: 'Stellar Jade Pack (1600)',
      type: 'Stellar Jade',
      description: 'Mega pack containing 1600 Stellar Jade - equivalent to 10 Warps with bonus crystal.',
      stock: 999,
      image: 'https://picsum.photos/seed/sj2/400/300',
      price: 249000,
    ),
  ];

  List<Resource> get resources => List.unmodifiable(_resources);

  List<Resource> getByType(String type) {
    return _resources.where((r) => r.type == type).toList();
  }

  List<Resource> search(String query) {
    final q = query.toLowerCase();
    return _resources.where((r) =>
      r.name.toLowerCase().contains(q) ||
      r.type.toLowerCase().contains(q) ||
      r.description.toLowerCase().contains(q)
    ).toList();
  }

  Future<void> addResource(Resource resource) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    _resources.add(resource);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateResource(Resource updated) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _resources.indexWhere((r) => r.id == updated.id);
    if (idx != -1) _resources[idx] = updated;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteResource(String id) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    _resources.removeWhere((r) => r.id == id);
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> buyResource(String resourceId, int quantity) async {
    final idx = _resources.indexWhere((r) => r.id == resourceId);
    if (idx == -1) return 'Resource not found';
    if (_resources[idx].stock < quantity) return 'Insufficient stock';
    _resources[idx].stock -= quantity;
    notifyListeners();
    return null;
  }
}

// ===================== CART SERVICE =====================
class CartService extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice => _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  void addToCart(Resource resource, int quantity) {
    final idx = _items.indexWhere((i) => i.resource.id == resource.id);
    if (idx != -1) {
      _items[idx].quantity += quantity;
    } else {
      _items.add(CartItem(resource: resource, quantity: quantity));
    }
    notifyListeners();
  }

  void removeFromCart(String resourceId) {
    _items.removeWhere((i) => i.resource.id == resourceId);
    notifyListeners();
  }

  void updateQuantity(String resourceId, int quantity) {
    final idx = _items.indexWhere((i) => i.resource.id == resourceId);
    if (idx != -1) {
      if (quantity <= 0) {
        _items.removeAt(idx);
      } else {
        _items[idx].quantity = quantity;
      }
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
