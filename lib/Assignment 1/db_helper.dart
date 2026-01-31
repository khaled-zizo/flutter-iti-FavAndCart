import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dessert.dart';

/// Helper class for managing SQLite database operations.
/// This class implements the Singleton pattern to ensure only one instance
/// of the database helper exists throughout the application. It handles
/// database initialization, creation, and CRUD (Create, Read, Update, Delete) operations.
class DatabaseHelper {
  /// Singleton instance of [DatabaseHelper].
  static final DatabaseHelper instance = DatabaseHelper._init();

  /// Private variable to hold the database object.
  static Database? _database;

  /// Private constructor to prevent external instantiation.
  DatabaseHelper._init();

  /// Getter for the database instance.
  /// If the database is already initialized, it returns the existing instance.
  /// Otherwise, it initializes the database and returns it.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('desserts.db');
    return _database!;
  }

  /// Initializes the database with the given [filePath].
  /// This method finds the correct local path for the database file
  /// and opens (or creates) the database.
  Future<Database> _initDB(String filePath) async {
    // Get the default databases path for the platform (Android/iOS).
    final dbPath = await getDatabasesPath();
    // Join the path with the filename to get the full path.
    final path = join(dbPath, filePath);

    // Open the database. If it doesn't exist, `onCreate` is called.
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  /// Creates the database table structure.
  /// This callback is executed only when the database is created for the first time.
  Future<void> _createDB(Database db, int version) async {
    // Standard ID type for SQLite primary key
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    // Standard text type
    const textType = 'TEXT NOT NULL';
    // Standard boolean type (stored as integer: 0 or 1)
    const boolType = 'INTEGER NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE desserts (
        id $idType,
        name $textType,
        calories $integerType,
        isSelected $boolType
      )
    ''');

    // Seed initial data into the database so the user sees something immediately.
    await _seedData(db);
  }

  /// Populates the database with initial dessert data.
  Future<void> _seedData(Database db) async {
    final List<Map<String, dynamic>> initialData = [
      {'name': 'Frozen yogurt', 'calories': 159, 'isSelected': 0},
      {'name': 'Ice cream sandwich', 'calories': 237, 'isSelected': 0},
      {'name': 'Eclair', 'calories': 262, 'isSelected': 0},
      {'name': 'Cupcake', 'calories': 305, 'isSelected': 0},
      {'name': 'Gingerbread', 'calories': 356, 'isSelected': 0},
      {'name': 'Jelly bean', 'calories': 375, 'isSelected': 0},
      {'name': 'Lollipop', 'calories': 392, 'isSelected': 0},
      {'name': 'Honeycomb', 'calories': 408, 'isSelected': 0},
      {'name': 'Donut', 'calories': 452, 'isSelected': 0},
      {'name': 'KitKat', 'calories': 518, 'isSelected': 0},
    ];

    // Batch insert for efficiency, though simple loop is fine for small data.
    for (var dessert in initialData) {
      await db.insert('desserts', dessert);
    }
  }

  /// Retrieves all desserts from the database.
  /// Returns a list of [Dessert] objects.
  Future<List<Dessert>> getDesserts() async {
    final db = await instance.database;

    // Query all rows from the 'desserts' table.
    final result = await db.query('desserts');

    // Convert the List<Map<String, dynamic>> to List<Dessert>.
    return result.map((json) => Dessert.fromMap(json)).toList();
  }

  /// Updates the selection status of a dessert.
  /// [id] is the ID of the dessert to update.
  /// [isSelected] is the new selection state.
  Future<void> toggleSelection(int id, bool isSelected) async {
    final db = await instance.database;

    await db.update(
      'desserts',
      {'isSelected': isSelected ? 1 : 0},
      where: 'id = ?', // Use prepared statements to prevent SQL injection.
      whereArgs: [id],
    );
  }

  /// Inserts a new dessert into the database.
  /// [dessert] is the object to be inserted.
  Future<void> insertDessert(Dessert dessert) async {
    final db = await instance.database;
    await db.insert('desserts', dessert.toMap());
  }
}
