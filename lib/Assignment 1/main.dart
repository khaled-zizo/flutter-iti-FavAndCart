import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dessert.dart';
import 'db_helper.dart';

/// Entry point of the application.
void main() {
  runApp(const MyApp());
}

/// The root widget of the application.
///
/// It sets up the [ChangeNotifierProvider] for state management and configures
/// the main [MaterialApp] with the theme and home screen.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Provide the DessertProvider to the entire widget tree under this point.
    return ChangeNotifierProvider(
      create: (context) => DessertProvider(),
      child: MaterialApp(
        title: 'Nutrition Data Table',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        home: const DessertScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

/// Manages the state for the Dessert application.
///
/// This provider handles loading desserts from the database, managing the list of desserts,
/// and calculating the total calories of selected items. It notifies listeners (widgets)
/// when the state changes so they can rebuild.
class DessertProvider with ChangeNotifier {
  /// Internal list of desserts.
  List<Dessert> _desserts = [];

  /// Loading state indicator.
  bool _isLoading = true;

  /// Public getter for the list of desserts.
  List<Dessert> get desserts => _desserts;

  /// Public getter for the loading state.
  bool get isLoading => _isLoading;

  /// Calculates the total calories of all selected desserts.
  ///
  /// It filters the list for selected items and then sums up their calories.
  int get totalCalories {
    return _desserts
        .where((d) => d.isSelected)
        .fold(0, (sum, item) => sum + item.calories);
  }

  /// Constructor initiates the data loading process.
  DessertProvider() {
    _loadDesserts();
  }

  /// Loads desserts from the SQLite database asynchronously.
  Future<void> _loadDesserts() async {
    _desserts = await DatabaseHelper.instance.getDesserts();
    _isLoading = false;
    // Notify widgets that the data has changed.
    notifyListeners();
  }

  /// Toggles the selection status of a dessert item.
  ///
  /// Updates both the local state (for immediate UI feedback) and the database.
  /// [dessert] is the item to toggle.
  /// [isSelected] is the new state (true/false) from the checkbox.
  Future<void> toggleSelection(Dessert dessert, bool? isSelected) async {
    if (isSelected == null || dessert.id == null) return;

    // Update local state first for responsiveness
    dessert.isSelected = isSelected;
    notifyListeners();

    // Update database to persist the change.
    await DatabaseHelper.instance.toggleSelection(dessert.id!, isSelected);
  }
}

/// The main screen displaying the list of desserts and the calorie summary.
class DessertScreen extends StatelessWidget {
  const DessertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data tables', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      // Use Consumer to access the DessertProvider instance.
      body: Consumer<DessertProvider>(
        builder: (context, provider, child) {
          // Show a loading spinner while data is being fetched.
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Show a message if there are no desserts.
          if (provider.desserts.isEmpty) {
            return const Center(child: Text('No data found'));
          }

          return Column(
            children: [
              // Expanded widget takes up the remaining available space.
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Dessert (100g serving)')),
                        DataColumn(label: Text('Calories'), numeric: true),
                      ],
                      // Map the list of desserts to DataRow widgets.
                      rows:
                          provider.desserts.map((dessert) {
                            return DataRow(
                              selected: dessert.isSelected,
                              // Callback when the row is selected/deselected.
                              onSelectChanged: (bool? selected) {
                                provider.toggleSelection(dessert, selected);
                              },
                              cells: [
                                DataCell(Text(dessert.name)),
                                DataCell(Text(dessert.calories.toString())),
                              ],
                            );
                          }).toList(),
                    ),
                  ),
                ),
              ),
              // Footer container displaying the total calories.
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.blue.withOpacity(0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Calories:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${provider.totalCalories}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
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
}
