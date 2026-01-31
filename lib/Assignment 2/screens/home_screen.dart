import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/products_provider.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';

/// The main dashboard screen displaying products and a bottom navigation bar.
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var _isInit = true;

  @override
  void didChangeDependencies() {
    // Initial data loading from permanent storage
    if (_isInit) {
      Provider.of<ProductsProvider>(context).loadFavorites();
      Provider.of<CartProvider>(context).loadCart();
      _isInit = false;
    }
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    // Top safe area padding for modern notched displays
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.black, // Dark Theme Background
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Custom Header Section ---
            Padding(
              padding: EdgeInsets.only(
                top: topPadding + 20,
                left: 20,
                right: 20,
                bottom: 20,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello,',
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.grey[400],
                          ),
                        ),
                        Text(
                          'Khalooda',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Avatar/Icon from local lib/media/icon.png
                  CircleAvatar(
                    radius: 25,
                    backgroundImage: AssetImage('lib/media/icon.png'),
                    backgroundColor: Colors.transparent,
                  ),
                ],
              ),
            ),

            // --- Product Grid Section ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Consumer<ProductsProvider>(
                builder:
                    (context, productsData, child) => GridView.builder(
                      shrinkWrap: true,
                      physics:
                          NeverScrollableScrollPhysics(), // Scroll handled by Column
                      padding: const EdgeInsets.all(10.0),
                      itemCount: productsData.items.length,
                      itemBuilder: (ctx, i) {
                        final product = productsData.items[i];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Product Image Card with Favorite button overlay
                            Expanded(
                              child: Stack(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      // Add item to cart when tapped
                                      Provider.of<CartProvider>(
                                        context,
                                        listen: false,
                                      ).addItem(
                                        product.id,
                                        product.price,
                                        product.title,
                                        product.imageUrl,
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).hideCurrentSnackBar();
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Added ${product.title} to cart!',
                                          ),
                                          duration: Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        color: Colors.grey[900],
                                        image: DecorationImage(
                                          image: AssetImage(product.imageUrl),
                                          fit: BoxFit.cover,
                                          alignment: Alignment.topCenter,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Favorite Toggle Button
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: CircleAvatar(
                                      backgroundColor: Colors.black54,
                                      radius: 16,
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: Icon(
                                          product.isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color:
                                              product.isFavorite
                                                  ? Color(0xFF8B0000)
                                                  : Colors.white,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          // Toggle favorite and save via Provider
                                          productsData.toggleFavorite(
                                            product.id,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              product.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '£${product.price}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        );
                      },
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                      ),
                    ),
              ),
            ),

            // --- Collection Banner ---
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  color: Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Winter\nCollections',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                        child: Image.asset(
                          'lib/media/Picture5.jpg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 80), // Padding for the bottom navigation bar
          ],
        ),
      ),
      // --- Bottom Navigation Bar Section ---
      bottomNavigationBar: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Color(0xFF121212),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(color: Colors.black26, blurRadius: 10, spreadRadius: 2),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Mockup icons
            IconButton(
              icon: Icon(
                Icons.home_outlined,
                size: 30,
                color: Color(0xFF8B0000),
              ),
              onPressed: () {},
            ),
            IconButton(
              icon: Icon(Icons.favorite_border, size: 30, color: Colors.grey),
              onPressed: () {},
            ),
            // Cart button with dynamic badge
            Stack(
              alignment: Alignment.topRight,
              children: [
                FloatingActionButton(
                  elevation: 0,
                  backgroundColor: Color(0xFF121212),
                  child: Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.grey,
                    size: 30,
                  ),
                  onPressed: () {
                    // Navigate to Cart Screen
                    Navigator.of(context).pushNamed(CartScreen.routeName);
                  },
                ),
                Consumer<CartProvider>(
                  builder:
                      (_, cart, ch) =>
                          cart.itemCount > 0
                              ? Positioned(
                                right: 8,
                                top: 8,
                                child: CircleAvatar(
                                  radius: 8,
                                  backgroundColor: Color(0xFF8B0000),
                                  child: Text(
                                    '${cart.itemCount}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              )
                              : Container(),
                ),
              ],
            ),
            IconButton(
              icon: Icon(
                Icons.chat_bubble_outline,
                size: 30,
                color: Colors.grey,
              ),
              onPressed: () {},
            ),
            IconButton(
              icon: Icon(Icons.person_outline, size: 30, color: Colors.grey),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
