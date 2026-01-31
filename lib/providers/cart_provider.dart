import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Represents an item currently in the shopping cart.
class CartItem {
  final String id;
  final String title;
  final int quantity;
  final double price;
  final String imageUrl;

  CartItem({
    required this.id,
    required this.title,
    required this.quantity,
    required this.price,
    required this.imageUrl,
  });

  /// Converts the CartItem into a Map for JSON serialization.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'quantity': quantity,
      'price': price,
      'imageUrl': imageUrl,
    };
  }

  /// Creates a CartItem from a Map (used during deserialization).
  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'],
      title: map['title'],
      quantity: map['quantity'],
      price: map['price'],
      imageUrl: map['imageUrl'],
    );
  }
}

/// Manages the state of the shopping cart and handles cart persistence.
class CartProvider with ChangeNotifier {
  // Store cart items in a map where key is the Product ID and value is the CartItem.
  Map<String, CartItem> _items = {};

  /// Returns a copy of the cart items.
  Map<String, CartItem> get items {
    return {..._items};
  }

  /// returns the number of unique products in the cart.
  int get itemCount {
    return _items.length;
  }

  /// Calculates the total cost of all items in the cart.
  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.price * cartItem.quantity;
    });
    return total;
  }

  /// Loads the cart data from SharedPreferences.
  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('userCart')) {
      return;
    }
    // Decode the JSON string back into a map and then into CartItem objects.
    final extractedCart =
        json.decode(prefs.getString('userCart')!) as Map<String, dynamic>;
    _items = {};
    extractedCart.forEach((prodId, cartItemData) {
      _items[prodId] = CartItem.fromMap(cartItemData);
    });
    notifyListeners();
  }

  /// Saves the current state of the cart to SharedPreferences as a JSON string.
  Future<void> saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = _items.map((key, item) => MapEntry(key, item.toMap()));
    prefs.setString('userCart', json.encode(cartData));
  }

  /// Adds a product to the cart or increments its quantity if it already exists.
  void addItem(String productId, double price, String title, String imageUrl) {
    if (_items.containsKey(productId)) {
      // If item is already in cart, increment quantity
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          title: existingCartItem.title,
          quantity: existingCartItem.quantity + 1,
          price: existingCartItem.price,
          imageUrl: existingCartItem.imageUrl,
        ),
      );
    } else {
      // If item is new, add it to the cart
      _items.putIfAbsent(
        productId,
        () => CartItem(
          id: DateTime.now().toString(),
          title: title,
          quantity: 1,
          price: price,
          imageUrl: imageUrl,
        ),
      );
    }
    saveCart(); // Persist changes
    notifyListeners();
  }

  /// Completely removes a product from the cart regardless of quantity.
  void removeItem(String productId) {
    _items.remove(productId);
    saveCart();
    notifyListeners();
  }

  /// Decrements the quantity of a product; removes it if quantity becomes less than 1.
  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) {
      return;
    }
    if (_items[productId]!.quantity > 1) {
      // Decrement quantity
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          title: existingCartItem.title,
          quantity: existingCartItem.quantity - 1,
          price: existingCartItem.price,
          imageUrl: existingCartItem.imageUrl,
        ),
      );
    } else {
      // If quantity is 1 and decrement is called, remove the item entirely
      _items.remove(productId);
    }
    saveCart();
    notifyListeners();
  }

  /// Clears all items from the cart.
  void clear() {
    _items = {};
    saveCart();
    notifyListeners();
  }
}
