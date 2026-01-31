import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/products_provider.dart';
import '../providers/cart_provider.dart';
import '../screens/home_screen.dart';
import '../screens/cart_screen.dart';

void main() {
  // Application Entry Point
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // MultiProvider is used to wrap the app with both product and cart state
    return MultiProvider(
      providers: [
        // Manages product data and favorites persistence
        ChangeNotifierProvider(create: (ctx) => ProductsProvider()),
        // Manages cart items and their persistence
        ChangeNotifierProvider(create: (ctx) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          // Dark Theme Configuration: Black and Dark Red
          brightness: Brightness.dark,
          scaffoldBackgroundColor: Colors.black,
          primaryColor: Color(0xFF8B0000), // Dark Red
          fontFamily: 'Lato',
        ),
        home: HomeScreen(), // Default screen
        routes: {
          // Register CartScreen route for named navigation
          CartScreen.routeName: (ctx) => CartScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
