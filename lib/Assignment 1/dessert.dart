/// Represents a Dessert item with nutritional information.
///
/// This model class is used to store data about a specific dessert, including
/// its unique ID, name, calorie count, and selection status.
class Dessert {
  /// Unique identifier for the dessert in the database.
  /// This is nullable because it is assigned by the database upon insertion.
  final int? id;

  /// The name of the dessert (e.g., "Frozen Yogurt").
  final String name;

  /// The number of calories in a 100g serving of the dessert.
  final int calories;

  /// Indicates whether the dessert is currently selected by the user.
  /// This is mutable as the user interacts with the checkbox.
  bool isSelected;

  /// Creates a [Dessert] instance.
  ///
  /// [id] is optional and typically null for new instances not yet saved to the DB.
  /// [name] and [calories] are required.
  /// [isSelected] defaults to `false`.
  Dessert({
    this.id,
    required this.name,
    required this.calories,
    this.isSelected = false,
  });

  /// Converts the [Dessert] instance into a Map.
  ///
  /// This method is essential for inserting or updating the dessert data
  /// into the SQLite database, which requires data in a Map<String, dynamic> format.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      // SQLite does not support boolean types directly, so we store it as an integer (1 for true, 0 for false).
      'isSelected': isSelected ? 1 : 0,
    };
  }

  /// Creates a [Dessert] instance from a Map.
  ///
  /// This factory constructor is used when retrieving data from the SQLite database.
  /// It maps the database columns back to the class properties.
  factory Dessert.fromMap(Map<String, dynamic> map) {
    return Dessert(
      id: map['id'],
      name: map['name'],
      calories: map['calories'],
      // Convert the integer stored in the database back to a boolean.
      isSelected: map['isSelected'] == 1,
    );
  }
}
