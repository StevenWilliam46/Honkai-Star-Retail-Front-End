import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'api_client.dart';

export '../models/models.dart';
export 'api_client.dart';

String _msg(Object e) => e is ApiException ? e.message : e.toString();

// ===================== AUTH SERVICE =====================
class AuthService extends ChangeNotifier {
  AuthService([ApiClient? api]) : api = api ?? ApiClient() {
    this.api.onUnauthorized = logout;
  }

  static const _tokenKey = 'auth_token';

  final ApiClient api;
  User? _currentUser;
  bool _isLoading = false;
  bool _isRestoring = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isRestoring => _isRestoring;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  /// Restores the session from the stored token (called on app start).
  Future<void> restoreSession() async {
    _isRestoring = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token == null) return;
      api.token = token;
      final data = await api.get('/auth/me');
      _currentUser = User.fromJson(data['user'], token: token);
    } catch (_) {
      api.token = null;
      _currentUser = null;
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) =>
      _authenticate('/auth/login', {'email': email, 'password': password});

  Future<String?> register(String name, String email, String password) =>
      _authenticate('/auth/register', {
        'name': name,
        'email': email,
        'password': password,
      });

  Future<String?> _authenticate(String path, Map<String, String> body) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await api.post(path, body);
      final token = data['token'] as String;
      api.token = token;
      _currentUser = User.fromJson(data['user'], token: token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      return null;
    } catch (e) {
      return _msg(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Changes the display name. Returns an error message, or null on success.
  Future<String?> updateName(String name) async {
    try {
      final data = await api.patch('/auth/me', {'name': name});
      _currentUser = User.fromJson(data['user'], token: _currentUser?.token);
      notifyListeners();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  void logout() {
    _currentUser = null;
    api.token = null;
    SharedPreferences.getInstance().then((p) => p.remove(_tokenKey));
    notifyListeners();
  }
}

// ===================== RESOURCE SERVICE =====================
class ResourceService extends ChangeNotifier {
  ResourceService([ApiClient? api]) : api = api ?? ApiClient();

  final ApiClient api;
  List<Resource> _resources = [];
  bool _isLoading = false;
  bool _loaded = false;
  String? _error;

  List<Resource> get resources => List.unmodifiable(_resources);
  bool get isLoading => _isLoading;
  bool get hasLoaded => _loaded;
  String? get error => _error;

  Resource? getResourceById(String id) {
    for (final r in _resources) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> fetch() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await api.get('/resources');
      _resources = (data['resources'] as List)
          .map((e) => Resource.fromJson(e as Map<String, dynamic>))
          .toList();
      _loaded = true;
    } catch (e) {
      _error = _msg(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> _body(Resource r) => {
    'name': r.name,
    'type': r.type,
    'description': r.description,
    'stock': r.stock,
    'price': r.price,
    'image': r.image,
  };

  /// Returns an error message, or null on success.
  Future<String?> addResource(Resource resource) async {
    try {
      final data = await api.post('/resources', _body(resource));
      _resources.add(Resource.fromJson(data['resource']));
      notifyListeners();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> updateResource(Resource resource) async {
    try {
      final data = await api.put('/resources/${resource.id}', _body(resource));
      final updated = Resource.fromJson(data['resource']);
      final i = _resources.indexWhere((r) => r.id == updated.id);
      if (i != -1) _resources[i] = updated;
      notifyListeners();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> deleteResource(String id) async {
    try {
      await api.delete('/resources/$id');
      _resources.removeWhere((r) => r.id == id);
      notifyListeners();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }
}

// ===================== CART SERVICE =====================
class CartService extends ChangeNotifier {
  CartService([ApiClient? api]) : api = api ?? ApiClient();

  static const double taxRate = 0.1;

  final ApiClient api;
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);
  double get total => _items.fold(0, (sum, i) => sum + i.subtotal);
  double get tax => (total * taxRate).roundToDouble();
  double get grandTotal => total + tax;

  int quantityOf(String resourceId) {
    for (final i in _items) {
      if (i.resource.id == resourceId) return i.quantity;
    }
    return 0;
  }

  void addToCart(Resource resource, int quantity) {
    final i = _items.indexWhere((x) => x.resource.id == resource.id);
    if (i != -1) {
      _items[i].quantity += quantity;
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
    final i = _items.indexWhere((x) => x.resource.id == resourceId);
    if (i == -1) return;
    if (quantity <= 0) {
      _items.removeAt(i);
    } else {
      _items[i].quantity = quantity;
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  /// Sends the order to the server. Throws [ApiException] on failure.
  Future<Order> checkout() async {
    final data = await api.post('/orders', {
      'items': _items
          .map((i) => {'resourceId': i.resource.id, 'quantity': i.quantity})
          .toList(),
    });
    clearCart();
    return Order.fromJson(data['order']);
  }
}

// ===================== ORDER SERVICE =====================
/// For users: their own order history. For admins: all orders + stats.
class OrderService extends ChangeNotifier {
  OrderService([ApiClient? api]) : api = api ?? ApiClient();

  final ApiClient api;
  List<Order> _orders = [];
  AdminStats? _stats;
  bool _isLoading = false;
  String? _error;

  List<Order> get orders => List.unmodifiable(_orders);
  AdminStats? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetch() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await api.get('/orders');
      _orders = (data['orders'] as List)
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _error = _msg(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchStats() async {
    try {
      final data = await api.get('/stats');
      _stats = AdminStats.fromJson(data as Map<String, dynamic>);
      notifyListeners();
    } catch (e) {
      _error = _msg(e);
      notifyListeners();
    }
  }

  void _replace(Order o) {
    final i = _orders.indexWhere((x) => x.id == o.id);
    if (i != -1) _orders[i] = o;
    notifyListeners();
  }

  Future<String?> cancel(String id) async {
    try {
      final data = await api.post('/orders/$id/cancel');
      _replace(Order.fromJson(data['order']));
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> updateStatus(String id, String status) async {
    try {
      final data = await api.patch('/orders/$id/status', {'status': status});
      _replace(Order.fromJson(data['order']));
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  void clear() {
    _orders = [];
    _stats = null;
    notifyListeners();
  }
}
