import 'package:flutter/foundation.dart';
import '../models/models.dart';

// ===================== RESOURCE SERVICE =====================
class ResourceService extends ChangeNotifier {
  final List<Resource> _resources = [
    Resource(
      id: '1',
      name: 'Stellar Light Cone',
      type: 'Light Cone',
      description: 'Increases ATK by 20% and enhances Crit DMG',
      stock: 10,
      image: 'https://picsum.photos/seed/lightcone1/400/300',
      price: 50000,
    ),
    Resource(
      id: '2',
      name: 'Celestial Relic',
      type: 'Relic',
      description: 'Powerful relic that boosts all stats',
      stock: 15,
      image: 'https://picsum.photos/seed/relic1/400/300',
      price: 30000,
    ),
    Resource(
      id: '3',
      name: 'Cosmic Material',
      type: 'Material',
      description: 'Essential crafting material for upgrades',
      stock: 50,
      image: 'https://picsum.photos/seed/material1/400/300',
      price: 5000,
    ),
  ];

  List<Resource> get resources => List.unmodifiable(_resources);

  Resource? getResourceById(String id) {
    try {
      return _resources.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> addResource(Resource resource) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _resources.add(resource);
    notifyListeners();
  }

  Future<void> updateResource(Resource resource) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _resources.indexWhere((r) => r.id == resource.id);
    if (index != -1) {
      _resources[index] = resource;
      notifyListeners();
    }
  }

  Future<void> deleteResource(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _resources.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}

// ===================== CART SERVICE =====================
class CartItem {
  final Resource resource;
  int quantity;

  CartItem({required this.resource, required this.quantity});

  double get subtotal => resource.price * quantity;
}

class CartService extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  double get total => _items.fold(0, (sum, item) => sum + item.subtotal);

  int get itemCount => _items.length;

  void addToCart(Resource resource, int quantity) {
    final existingIndex = _items.indexWhere(
      (item) => item.resource.id == resource.id,
    );

    if (existingIndex != -1) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(CartItem(resource: resource, quantity: quantity));
    }
    notifyListeners();
  }

  void removeFromCart(String resourceId) {
    _items.removeWhere((item) => item.resource.id == resourceId);
    notifyListeners();
  }

  void updateQuantity(String resourceId, int quantity) {
    final item = _items.firstWhere(
      (item) => item.resource.id == resourceId,
      orElse: () => CartItem(
        resource: Resource(
          id: '',
          name: '',
          type: '',
          description: '',
          stock: 0,
          image: '',
          price: 0,
        ),
        quantity: 0,
      ),
    );

    if (item.quantity != 0) {
      if (quantity <= 0) {
        removeFromCart(resourceId);
      } else {
        item.quantity = quantity;
        notifyListeners();
      }
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  Future<void> checkout() async {
    await Future.delayed(const Duration(seconds: 1));
    clearCart();
  }
}

// ===================== AUTH SERVICE =====================
class AuthService extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  // Dummy users for demo
  final List<User> _dummyUsers = [
    User(
      id: '1',
      name: 'Admin User',
      email: 'admin@example.com',
      role: 'admin',
      token: 'admin_token_123',
    ),
    User(
      id: '2',
      name: 'John User',
      email: 'user@example.com',
      role: 'user',
      token: 'user_token_123',
    ),
  ];

  Future<String?> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Validate email format
      if (!_isValidEmail(email)) {
        return 'Email format is invalid';
      }

      // Validate password
      if (password.length < 6) {
        return 'Password must be at least 6 characters';
      }

      // Check if email already exists
      if (_dummyUsers.any((u) => u.email == email)) {
        return 'Email already registered';
      }

      await Future.delayed(const Duration(milliseconds: 800));

      final newUser = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: email,
        role: 'user',
        token: 'user_token_${DateTime.now().millisecondsSinceEpoch}',
      );

      _dummyUsers.add(newUser);
      _currentUser = newUser;
      notifyListeners();
      return null; // No error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (email.isEmpty || password.isEmpty) {
        return 'Email and password are required';
      }

      if (!_isValidEmail(email)) {
        return 'Email format is invalid';
      }

      await Future.delayed(const Duration(milliseconds: 800));

      final user = _dummyUsers.firstWhere(
        (u) => u.email == email,
        orElse: () => User(id: '', name: '', email: '', role: ''),
      );

      if (user.id.isEmpty) {
        return 'Email not found';
      }

      // For demo purposes, accept any password
      if (password.isEmpty) {
        return 'Password is required';
      }

      _currentUser = user;
      notifyListeners();
      return null; // No error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }
}

// ===================== USER MODEL (partial - see models.dart for complete) =====================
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

  bool get isAdmin => role == 'admin';
}
