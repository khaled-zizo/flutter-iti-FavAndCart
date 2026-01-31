import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

/// Manages the state of all products and handles favorite persistence.
class ProductsProvider with ChangeNotifier {
  // Hardcoded list of products using local assets.
  List<Product> _items = [
    Product(
      id: 'p1',
      title: 'Jacket Boucle',
      description: 'A nice jacket.',
      price: 55.00,
      imageUrl: 'lib/media/Picture1.jpg',
    ),
    Product(
      id: 'p2',
      title: 'Jacket Boucle',
      description: 'Another nice jacket.',
      price: 65.00,
      imageUrl: 'lib/media/Picture2.jpg',
    ),
    Product(
      id: 'p3',
      title: 'Jacket Boucle',
      description: 'Yet another nice jacket.',
      price: 85.00,
      imageUrl: 'lib/media/Picture3.jpg',
    ),
    Product(
      id: 'p4',
      title: 'Jacket Boucle',
      description: 'Nice jacket again.',
      price: 72.59,
      imageUrl: 'lib/media/Picture4.jpg',
    ),
  ];

  /// Returns a copy of the product list to prevent direct external modification.
  List<Product> get items {
    return [..._items];
  }

  /// Returns a list of products marked as favorites.
  List<Product> get favoriteItems {
    return _items.where((prodItem) => prodItem.isFavorite).toList();
  }

  /// Finds a product by its unique ID.
  Product findById(String id) {
    return _items.firstWhere((prod) => prod.id == id);
  }

  /// Loads the favorite status of products from SharedPreferences.
  /// This ensures favorites persist even after the app is restarted.
  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? favoriteIds = prefs.getStringList('userFavorites');
    if (favoriteIds == null) {
      return;
    }
    // Update the isFavorite status of each product based on the saved IDs.
    for (var prod in _items) {
      if (favoriteIds.contains(prod.id)) {
        prod.isFavorite = true;
      } else {
        prod.isFavorite = false;
      }
    }
    notifyListeners(); // Notify UI to refresh
  }

  /// Toggles the favorite status of a product and saves the updated list to SharedPreferences.
  Future<void> toggleFavorite(String id) async {
    final prodIndex = _items.indexWhere((prod) => prod.id == id);
    if (prodIndex >= 0) {
      _items[prodIndex].toggleFavoriteStatus();
      notifyListeners(); // Refresh UI immediately for responsiveness

      // Save current favorite product IDs to permanent storage
      final prefs = await SharedPreferences.getInstance();
      final List<String> favoriteIds =
          _items
              .where((prod) => prod.isFavorite)
              .map((prod) => prod.id)
              .toList();
      prefs.setStringList('userFavorites', favoriteIds);
    }
  }
}
