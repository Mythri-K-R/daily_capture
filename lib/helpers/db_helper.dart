import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:daily_capture/models/photo_model.dart';

class DbHelper {
  static Database? _database; // Singleton instance of the database
  static const String tableName = 'photos'; // Table name for photos

  // Private constructor to prevent direct instantiation
  DbHelper._privateConstructor();
  static final DbHelper instance = DbHelper._privateConstructor();

  // Getter for the database instance. Initializes if not already initialized.
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDb();
    return _database!;
  }

  // Initializes the database.
  static Future<Database> initDb() async {
    // Get the default database location for the platform.
    String path = join(await getDatabasesPath(), 'daily_capture.db');

    // Open the database and create the 'photos' table if it doesn't exist.
    return await openDatabase(
      path,
      version: 1, // Database version
      onCreate: (db, version) async {
        // SQL to create the 'photos' table
        await db.execute('''
          CREATE TABLE $tableName(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            path TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Inserts a new photo into the database.
  static Future<int> insertPhoto(Photo photo) async {
    final db = await database;
    // Insert the Photo object into the table.
    // `conflictAlgorithm` replaces any existing data with the new data.
    return await db.insert(
      tableName,
      photo.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Retrieves all photos for a specific date.
  static Future<List<Photo>> getPhotosForDate(String date) async {
    final db = await database;
    // Query the table for all photos where the 'date' column matches the given date.
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'date = ?', // Use '?' as a placeholder for the date parameter
      whereArgs: [date], // Provide the date value
    );

    // Convert the List<Map<String, dynamic>> into a List<Photo).
    return List.generate(maps.length, (i) {
      return Photo.fromMap(maps[i]);
    });
  }

  // Retrieves all photos from the database.
  static Future<List<Photo>> getPhotosForAllDates() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableName);
    return List.generate(maps.length, (i) {
      return Photo.fromMap(maps[i]);
    });
  }

  // Deletes a photo from the database by its ID.
  static Future<int> deletePhoto(int id) async {
    final db = await database;
    // Delete the photo where the 'id' matches the given id.
    return await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
