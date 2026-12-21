import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ================= AUTH =================
class ClientProfile {
  final String id;
  final String fullName;
  final String phone;
  final String email;
  final double walletCfa;
  final String avatarBase64;

  const ClientProfile({
    required this.id,
    required this.fullName,
    required this.phone,
    this.email = '',
    this.walletCfa = 0,
    this.avatarBase64 = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'phone': phone,
    'email': email,
    'walletCfa': walletCfa,
    'avatarBase64': avatarBase64,
  };

  factory ClientProfile.fromJson(Map<String, dynamic> j) => ClientProfile(
    id: j['id'] as String,
    fullName: j['fullName'] as String,
    phone: j['phone'] as String,
    email: (j['email'] ?? '') as String,
    walletCfa: (j['walletCfa'] ?? 0).toDouble(),
    avatarBase64: (j['avatarBase64'] ?? '') as String,
  );

  ClientProfile copyWith({double? walletCfa, String? avatarBase64}) =>
      ClientProfile(
        id: id,
        fullName: fullName,
        phone: phone,
        email: email,
        walletCfa: walletCfa ?? this.walletCfa,
        avatarBase64: avatarBase64 ?? this.avatarBase64,
      );
}

class AuthManager extends ChangeNotifier {
  AuthManager._();
  static final AuthManager instance = AuthManager._();
  static const _key = 'cox_client_profile';

  ClientProfile? _profile;
  bool _loaded = false;

  ClientProfile? get profile => _profile;
  bool get isLoggedIn => _profile != null;
  bool get loaded => _loaded;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        _profile = ClientProfile.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save(ClientProfile p) async {
    _profile = p;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(p.toJson()));
    notifyListeners();
  }

  Future<void> register({
    required String fullName,
    required String phone,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    await _save(
      ClientProfile(
        id: 'CL-${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName,
        phone: phone,
      ),
    );
  }

  Future<void> login({required String phone, required String password}) async {
    await Future.delayed(const Duration(seconds: 2));
    await _save(
      ClientProfile(
        id: _profile?.id ?? 'CL-${DateTime.now().millisecondsSinceEpoch}',
        fullName: _profile?.fullName ?? 'Client Cox & Bros',
        phone: phone,
        walletCfa: _profile?.walletCfa ?? 0,
        avatarBase64: _profile?.avatarBase64 ?? '',
      ),
    );
  }

  Future<void> updateAvatar(String base64Image) async {
    if (_profile == null) return;
    await _save(_profile!.copyWith(avatarBase64: base64Image));
  }

  Future<void> topUpWallet(double amount) async {
    if (_profile == null) return;
    await _save(_profile!.copyWith(walletCfa: _profile!.walletCfa + amount));
  }

  Future<void> logout() async {
    _profile = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    notifyListeners();
  }
}

// ================= HISTORIQUE =================
class ClientOrder {
  final String id;
  final DateTime createdAt;
  final String productSummary;
  final int totalCfa;
  final String deliveryMode;
  final String location;
  final String managerName;
  final String delivererName;
  final String delivererId;
  final String status;

  const ClientOrder({
    required this.id,
    required this.createdAt,
    required this.productSummary,
    required this.totalCfa,
    required this.deliveryMode,
    required this.location,
    required this.managerName,
    required this.delivererName,
    required this.delivererId,
    required this.status,
  });

  String get formattedDate {
    String two(int v) => v.toString().padLeft(2, '0');
    final d = createdAt;
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'productSummary': productSummary,
    'totalCfa': totalCfa,
    'deliveryMode': deliveryMode,
    'location': location,
    'managerName': managerName,
    'delivererName': delivererName,
    'delivererId': delivererId,
    'status': status,
  };

  factory ClientOrder.fromJson(Map<String, dynamic> j) => ClientOrder(
    id: j['id'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
    productSummary: j['productSummary'] as String,
    totalCfa: (j['totalCfa'] as num).toInt(),
    deliveryMode: j['deliveryMode'] as String,
    location: j['location'] as String,
    managerName: j['managerName'] as String,
    delivererName: j['delivererName'] as String,
    delivererId: j['delivererId'] as String,
    status: j['status'] as String,
  );
}

class OrderHistoryManager extends ChangeNotifier {
  OrderHistoryManager._();
  static final OrderHistoryManager instance = OrderHistoryManager._();
  static const _key = 'cox_client_orders';

  final List<ClientOrder> _orders = [];
  List<ClientOrder> get orders => List.unmodifiable(_orders);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _orders
          ..clear()
          ..addAll(
            list.map((e) => ClientOrder.fromJson(e as Map<String, dynamic>)),
          );
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_orders.map((o) => o.toJson()).toList()),
    );
  }

  Future<void> addOrder(ClientOrder order) async {
    _orders.insert(0, order);
    await _save();
    notifyListeners();
  }

  Future<void> removeOrder(String id) async {
    _orders.removeWhere((o) => o.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> clear() async {
    _orders.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    notifyListeners();
  }
}

// ================= PANIER =================
class CartItem {
  final String id;
  final String title;
  final String subtitle;
  final int unitPriceCfa;
  final String imageAsset;
  final int quantity;

  const CartItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.unitPriceCfa,
    required this.imageAsset,
    required this.quantity,
  });

  int get totalCfa => unitPriceCfa * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
    id: id,
    title: title,
    subtitle: subtitle,
    unitPriceCfa: unitPriceCfa,
    imageAsset: imageAsset,
    quantity: quantity ?? this.quantity,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'unitPriceCfa': unitPriceCfa,
    'imageAsset': imageAsset,
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
    id: j['id'] as String,
    title: j['title'] as String,
    subtitle: j['subtitle'] as String,
    unitPriceCfa: (j['unitPriceCfa'] as num).toInt(),
    imageAsset: j['imageAsset'] as String,
    quantity: (j['quantity'] as num).toInt(),
  );
}

class CartManager extends ChangeNotifier {
  CartManager._();
  static final CartManager instance = CartManager._();
  static const _cartKey = 'cox_pending_cart';

  final List<CartItem> _items = [];
  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (s, e) => s + e.quantity);
  int get totalCfa => _items.fold(0, (s, e) => s + e.totalCfa);
  bool get isEmpty => _items.isEmpty;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cartKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _items
          ..clear()
          ..addAll(
            list.map((e) => CartItem.fromJson(e as Map<String, dynamic>)),
          );
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    if (_items.isEmpty) {
      await prefs.remove(_cartKey);
    } else {
      await prefs.setString(
        _cartKey,
        jsonEncode(_items.map((e) => e.toJson()).toList()),
      );
    }
  }

  void addItem({
    required String id,
    required String title,
    required String subtitle,
    required int unitPriceCfa,
    required String imageAsset,
    int quantity = 1,
  }) {
    final i = _items.indexWhere((e) => e.id == id && e.subtitle == subtitle);
    if (i >= 0) {
      _items[i] = _items[i].copyWith(quantity: _items[i].quantity + quantity);
    } else {
      _items.add(
        CartItem(
          id: id,
          title: title,
          subtitle: subtitle,
          unitPriceCfa: unitPriceCfa,
          imageAsset: imageAsset,
          quantity: quantity,
        ),
      );
    }
    _save();
    notifyListeners();
  }

  void decrement(String id, String subtitle) {
    final i = _items.indexWhere((e) => e.id == id && e.subtitle == subtitle);
    if (i < 0) return;
    final current = _items[i];
    if (current.quantity > 1) {
      _items[i] = current.copyWith(quantity: current.quantity - 1);
    } else {
      _items.removeAt(i);
    }
    _save();
    notifyListeners();
  }

  void removeOne(String id, String subtitle) => decrement(id, subtitle);

  void increment(String id, String subtitle) {
    final i = _items.indexWhere((e) => e.id == id && e.subtitle == subtitle);
    if (i < 0) return;
    _items[i] = _items[i].copyWith(quantity: _items[i].quantity + 1);
    _save();
    notifyListeners();
  }

  void updateQuantity(String id, String subtitle, int quantity) {
    final i = _items.indexWhere((e) => e.id == id && e.subtitle == subtitle);
    if (i < 0) return;
    if (quantity <= 0) {
      _items.removeAt(i);
    } else {
      _items[i] = _items[i].copyWith(quantity: quantity);
    }
    _save();
    notifyListeners();
  }

  void updateItem({
    required String oldId,
    required String oldSubtitle,
    required String newId,
    required String newTitle,
    required String newSubtitle,
    required int newUnitPriceCfa,
    required String newImageAsset,
    required int newQuantity,
  }) {
    final i = _items.indexWhere(
      (e) => e.id == oldId && e.subtitle == oldSubtitle,
    );
    if (i < 0) return;
    if (newQuantity <= 0) {
      _items.removeAt(i);
    } else {
      _items[i] = CartItem(
        id: newId,
        title: newTitle,
        subtitle: newSubtitle,
        unitPriceCfa: newUnitPriceCfa,
        imageAsset: newImageAsset,
        quantity: newQuantity,
      );
    }
    _save();
    notifyListeners();
  }

  void removeItem(String id, String subtitle) {
    _items.removeWhere((e) => e.id == id && e.subtitle == subtitle);
    _save();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _save();
    notifyListeners();
  }
}

// ================= CATÉGORIES =================
class FoodCategory {
  final String id;
  final String name;
  final String description;
  final String imageAsset;

  const FoodCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.imageAsset,
  });
}

const List<FoodCategory> allCategories = [
  FoodCategory(
    id: 'burgers',
    name: 'Burgers',
    description: 'Cheeseburgers et burgers croustillants.',
    imageAsset: 'assets/fast_food_catalog/burgers.jpg',
  ),
  FoodCategory(
    id: 'shawarmas',
    name: 'Shawarmas',
    description: 'Shawarmas bœuf, poulet et falafel.',
    imageAsset: 'assets/fast_food_catalog/shawarmas.jpg',
  ),
  FoodCategory(
    id: 'tacos',
    name: 'Tacos',
    description: 'Tacos bœuf, poulet, poisson et veggie.',
    imageAsset: 'assets/fast_food_catalog/tacos.jpg',
  ),
  FoodCategory(
    id: 'hotdogs',
    name: 'Hot-dogs',
    description: 'Hot-dogs classiques et gourmands.',
    imageAsset: 'assets/fast_food_catalog/hotdogs.jpg',
  ),
  FoodCategory(
    id: 'salads',
    name: 'Salades',
    description: 'Salades fraîches et composées.',
    imageAsset: 'assets/fast_food_catalog/salads.jpg',
  ),
  FoodCategory(
    id: 'fries',
    name: 'Frites',
    description: 'Frites fines, ondulées et chargées.',
    imageAsset: 'assets/fast_food_catalog/fries.jpg',
  ),
  FoodCategory(
    id: 'pizzas',
    name: 'Pizzas',
    description: 'Pizzas signatures et sur mesure.',
    imageAsset: 'assets/fast_food_catalog/pizzas.jpg',
  ),
  FoodCategory(
    id: 'sandwiches',
    name: 'Sandwichs',
    description: 'Club, grilled cheese et poulet croustillant.',
    imageAsset: 'assets/fast_food_catalog/sandwiches.jpg',
  ),
  FoodCategory(
    id: 'wraps',
    name: 'Wraps',
    description: 'Wraps poulet, falafel et bœuf.',
    imageAsset: 'assets/fast_food_catalog/wraps.jpg',
  ),
  FoodCategory(
    id: 'noodles',
    name: 'Nouilles',
    description: 'Ramen, pad thaï et nouilles sautées.',
    imageAsset: 'assets/fast_food_catalog/noodles.jpg',
  ),
  FoodCategory(
    id: 'desserts',
    name: 'Desserts',
    description: 'Cheesecake, brownie, donuts et churros.',
    imageAsset: 'assets/fast_food_catalog/desserts.jpg',
  ),
  FoodCategory(
    id: 'drinks',
    name: 'Boissons',
    description: 'Limonade, thé glacé et café glacé.',
    imageAsset: 'assets/fast_food_catalog/drinks.jpg',
  ),
  FoodCategory(
    id: 'breakfast',
    name: 'Petits-déjeuners',
    description: 'Pancakes, œufs, gaufres et toasts.',
    imageAsset: 'assets/fast_food_catalog/breakfast.jpg',
  ),
  FoodCategory(
    id: 'menus',
    name: 'Menus & Combos',
    description: 'Plateaux burger, poulet et pizza.',
    imageAsset: 'assets/fast_food_catalog/menus.jpg',
  ),
  FoodCategory(
    id: 'fried_chicken',
    name: 'Pack KFC / Poulet frit',
    description: 'Buckets, ailes, tenders et pilons.',
    imageAsset: 'assets/fast_food_catalog/fried_chicken.jpg',
  ),
  FoodCategory(
    id: 'ice_cream',
    name: 'Glaces',
    description: 'Cornets, coupes et sundaes.',
    imageAsset: 'assets/fast_food_catalog/ice_cream.jpg',
  ),
  FoodCategory(
    id: 'fruit_juices',
    name: 'Jus de fruits',
    description: 'Orange, pastèque, mangue et mélanges.',
    imageAsset: 'assets/fast_food_catalog/fruit_juices.jpg',
  ),
  FoodCategory(
    id: 'milkshakes',
    name: 'Milk-shakes',
    description: 'Chocolat, vanille, banane et fruits rouges.',
    imageAsset: 'assets/fast_food_catalog/milkshakes.jpg',
  ),
];

FoodCategory? categoryById(String id) {
  for (final c in allCategories) {
    if (c.id == id) return c;
  }
  return null;
}
