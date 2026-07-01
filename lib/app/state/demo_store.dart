import 'package:flutter/foundation.dart';

import '../../data/demo_data.dart';
import 'navigation_audit_store.dart';
import '../../domain/models/cart_item.dart';
import '../../domain/models/demo_order.dart';
import '../../domain/models/product.dart';

class DemoStore extends ChangeNotifier {
  DemoStore({NavigationAuditStore? audit}) : _audit = audit;

  final NavigationAuditStore? _audit;

  bool _isLoggedIn = false;
  String? _pendingLocation;
  String _search = '';
  String _sortBy = 'newest';
  String _selectedCategory = 'Tất cả';
  int _orderCounter = 1;

  final List<CartItem> _cartItems = [
    CartItem(product: demoProducts[0], quantity: 1),
    CartItem(product: demoProducts[2], quantity: 2),
    CartItem(product: demoProducts[3], quantity: 4),
  ];

  final List<DemoOrder> _orders = [
    DemoOrder(
      id: 'order_shop_001',
      summaryLines: const [
        'Gấu bông mascot UMT x1',
        'Túi tote UMT (Trắng) x2',
        'Balo UMT cao cấp (Đen) x4',
      ],
      total: 1680000,
      createdAtLabel: '22/06 10:30',
      qrCode: 'SHOP-d27cf7f3-ba36-40d4-b57c-a6c0f0ff4dad',
    ),
  ];

  bool get isLoggedIn => _isLoggedIn;
  String? get pendingLocation => _pendingLocation;
  String get selectedCategory => _selectedCategory;
  String get sortBy => _sortBy;
  String get search => _search;
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  List<DemoOrder> get activeOrders =>
      List.unmodifiable(_orders.where((order) => order.status == OrderStatus.placed));
  List<DemoOrder> get historyOrders =>
      List.unmodifiable(_orders.where((order) => order.status != OrderStatus.placed));

  List<Product> get featuredProducts =>
      demoProducts.where((product) => product.featured).toList(growable: false);

  List<Product> get filteredProducts {
    Iterable<Product> products = demoProducts;

    if (_selectedCategory != 'Tất cả') {
      products = products.where((product) => product.category == _selectedCategory);
    }

    if (_search.trim().isNotEmpty) {
      final query = _search.toLowerCase();
      products = products.where((product) {
        return product.name.toLowerCase().contains(query) ||
            product.category.toLowerCase().contains(query);
      });
    }

    final result = products.toList();
    switch (_sortBy) {
      case 'price_asc':
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'name':
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      default:
        break;
    }
    return result;
  }

  Product productById(String id) {
    return demoProducts.firstWhere((product) => product.id == id);
  }

  DemoOrder? orderById(String id) {
    for (final order in _orders) {
      if (order.id == id) {
        return order;
      }
    }
    return null;
  }

  void login() {
    _isLoggedIn = true;
    _audit?.log(
      kind: NavigationEventKind.auth,
      summary: 'login',
      detail: 'isLoggedIn = true',
    );
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _audit?.log(
      kind: NavigationEventKind.auth,
      summary: 'logout',
      detail: 'isLoggedIn = false',
    );
    notifyListeners();
  }

  void rememberPendingLocation(String location) {
    _pendingLocation = location;
  }

  String consumePendingLocation() {
    final target = _pendingLocation;
    _pendingLocation = null;
    return target ?? '/shop';
  }

  void updateSearch(String value) {
    _search = value;
    notifyListeners();
  }

  void applyFilter({
    required String category,
    required String sortBy,
  }) {
    _selectedCategory = category;
    _sortBy = sortBy;
    notifyListeners();
  }

  void resetFilter() {
    _selectedCategory = 'Tất cả';
    _sortBy = 'newest';
    _search = '';
    notifyListeners();
  }

  void addToCart(Product product, int quantity) {
    CartItem? existing;
    for (final item in _cartItems) {
      if (item.product.id == product.id) {
        existing = item;
        break;
      }
    }
    if (existing != null) {
      existing.quantity += quantity;
    } else {
      _cartItems.add(CartItem(product: product, quantity: quantity));
    }
    notifyListeners();
  }

  void updateCartQuantity(String productId, int quantity) {
    CartItem? item;
    for (final entry in _cartItems) {
      if (entry.product.id == productId) {
        item = entry;
        break;
      }
    }
    if (item == null) return;
    item.quantity = quantity.clamp(1, 99);
    notifyListeners();
  }

  void removeCartItem(String productId) {
    _cartItems.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  int get cartCount => _cartItems.fold<int>(0, (sum, item) => sum + item.quantity);
  int get cartTotal => _cartItems.fold<int>(0, (sum, item) => sum + item.lineTotal);

  DemoOrder checkout() {
    final orderId = 'order_shop_${_orderCounter.toString().padLeft(3, '0')}';
    _orderCounter++;
    final order = DemoOrder(
      id: orderId,
      summaryLines: _cartItems
          .map((item) => '${item.product.name}${item.product.variantHint == null ? '' : ' (${item.product.variantHint})'} x${item.quantity}')
          .toList(growable: false),
      total: cartTotal,
      createdAtLabel: 'Hôm nay',
      qrCode: 'SHOP-$orderId',
    );
    _orders.insert(0, order);
    _cartItems.clear();
    notifyListeners();
    return order;
  }

  void cancelOrder(String orderId) {
    final order = orderById(orderId);
    if (order == null) return;
    order.status = OrderStatus.cancelled;
    notifyListeners();
  }
}
