import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

/// Displays the list of items added to the cart and handles quantity adjustments.
class CartScreen extends StatelessWidget {
  // routeName used for named navigation in main.dart
  static const routeName = '/cart';

  @override
  Widget build(BuildContext context) {
    // Top safe area padding
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.black, // Consistent Dark Theme
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          final cartItems = cart.items.values.toList();
          return Column(
            children: [
              // --- Custom Header ---
              Padding(
                padding: EdgeInsets.only(
                  top: topPadding + 10,
                  left: 20,
                  right: 20,
                  bottom: 20,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      backgroundColor: Color(0xFF121212),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          'My Cart',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${cart.itemCount} Items',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                    // Counterpart icon for balance
                    CircleAvatar(
                      backgroundColor: Color(0xFF121212),
                      child: IconButton(
                        icon: Icon(
                          Icons.shopping_bag_outlined,
                          color: Colors.white,
                        ),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
              ),

              // --- Scrollable list of Cart Items ---
              Expanded(
                child: ListView.builder(
                  itemCount: cart.items.length,
                  itemBuilder: (ctx, i) {
                    final item = cartItems[i];
                    final productId = cart.items.keys.toList()[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 10.0,
                      ),
                      child: Row(
                        children: [
                          // Item Image from local assets
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Color(0xFF1E1E1E),
                              borderRadius: BorderRadius.circular(15),
                              image: DecorationImage(
                                image: AssetImage(item.imageUrl),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(width: 15),
                          // Item details: Title, Size, Price, and Controls
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'XL',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 5),
                                Row(
                                  children: [
                                    Text(
                                      '£${item.price.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      '£${(item.price * 1.5).toStringAsFixed(0)}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Increment/Decrement quantity controls
                                    Row(
                                      children: [
                                        _buildQuantityButton(
                                          icon: Icons.add,
                                          onTap: () {
                                            cart.addItem(
                                              productId,
                                              item.price,
                                              item.title,
                                              item.imageUrl,
                                            );
                                          },
                                        ),
                                        SizedBox(width: 15),
                                        Text(
                                          '${item.quantity}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(width: 15),
                                        _buildQuantityButton(
                                          icon: Icons.remove,
                                          onTap: () {
                                            // Handle persistence and removal logic in Provider
                                            cart.removeSingleItem(productId);
                                          },
                                        ),
                                      ],
                                    ),
                                    // Trash Icon for quick removal
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete_outline,
                                        color: Color(0xFF8B0000),
                                      ),
                                      onPressed: () {
                                        cart.removeItem(productId);
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // --- Bottom Summary Overlay ---
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Color(0xFF121212),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    _buildSummaryRow(
                      'Sub total :',
                      '£${cart.totalAmount.toStringAsFixed(2)}',
                    ),
                    SizedBox(height: 15),
                    _buildSummaryRow('Shipping :', '£12.50'),
                    SizedBox(height: 15),
                    Divider(color: Colors.grey[800]),
                    SizedBox(height: 15),
                    _buildSummaryRow(
                      'Bag Total :',
                      '£${(cart.totalAmount + 12.50).toStringAsFixed(2)}',
                      isTotal: true,
                    ),
                    SizedBox(height: 25),
                    // Checkout CTA
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF8B0000), // Dark Red
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Checkout',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Helper widget for rendering circular + and - buttons
  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[800]!),
          shape: BoxShape.circle,
          color: Colors.transparent,
        ),
        child: Icon(icon, size: 16, color: Colors.white70),
      ),
    );
  }

  /// Helper widget for the summary rows (Subtotal, Shipping, Total)
  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 16)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTotal ? 20 : 18,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
