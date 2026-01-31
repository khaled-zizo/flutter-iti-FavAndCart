/// Represents a single product in the application.
class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String
  imageUrl; // Path to the product image (can be network or local asset)
  bool isFavorite; // Tracks if the product is marked as a favorite

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.isFavorite = false,
  });

  /// Toggles the favorite status of the product.
  void toggleFavoriteStatus() {
    isFavorite = !isFavorite;
  }
}
