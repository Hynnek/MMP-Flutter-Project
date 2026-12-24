import 'package:bungkus_lagi/models/app_notification.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/models/food_claim.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

const _dbName = 'bungkus_lagi.db';
const _dbVersion = 1;

const _createFoodsTable = '''
  CREATE TABLE foods (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    sellerName TEXT NOT NULL,
    category TEXT NOT NULL,
    image TEXT NOT NULL,
    isFree INTEGER NOT NULL,
    distanceKm REAL NOT NULL,
    remainingPortion INTEGER NOT NULL,
    pickupDeadline TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    pickupAddress TEXT NOT NULL DEFAULT '',
    price REAL NOT NULL DEFAULT 0,
    latitude REAL NOT NULL DEFAULT -7.2575,
    longitude REAL NOT NULL DEFAULT 112.7521,
    createdAt TEXT NOT NULL,
    position INTEGER NOT NULL DEFAULT 0
  )
''';

const _createClaimsTable = '''
  CREATE TABLE claims (
    id TEXT PRIMARY KEY,
    foodId TEXT NOT NULL,
    foodTitle TEXT NOT NULL,
    sellerName TEXT NOT NULL,
    portions INTEGER NOT NULL,
    pickupDeadline TEXT NOT NULL,
    claimedAt TEXT NOT NULL,
    status TEXT NOT NULL
  )
''';

const _createNotificationsTable = '''
  CREATE TABLE notifications (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    createdAt TEXT NOT NULL,
    isRead INTEGER NOT NULL DEFAULT 0
  )
''';

class FoodDb {
  FoodDb({this._databaseFactory});

  final DatabaseFactory? _databaseFactory;
  Database? _database;

  Future<Database> _openDatabase() async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    try {
      final dbPath = _databaseFactory != null
          ? p.join(await _databaseFactory.getDatabasesPath(), _dbName)
          : p.join(await getDatabasesPath(), _dbName);

      Future<void> onCreate(Database db, int version) async {
        await db.execute(_createFoodsTable);
        await db.execute(_createClaimsTable);
        await db.execute(_createNotificationsTable);
      }

      _database = _databaseFactory != null
          ? await _databaseFactory.openDatabase(
              dbPath,
              options: OpenDatabaseOptions(
                version: _dbVersion,
                onCreate: onCreate,
              ),
            )
          : await openDatabase(
              dbPath,
              version: _dbVersion,
              onCreate: onCreate,
            );
      return _database!;
    } on DatabaseException catch (error) {
      throw Exception('Tidak dapat membuka database SQLite: ${error.result}');
    }
  }

  Future<void> saveFoods(List<FoodItm> foods) async {
    final db = await _openDatabase();
    await db.transaction((txn) async {
      final batch = txn.batch();
      batch.delete('foods');
      for (var index = 0; index < foods.length; index++) {
        batch.insert(
          'foods',
          foods[index].toMap(position: index),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Food>> getFoods() async {
    final db = await _openDatabase();
    final rows = await db.query('foods', orderBy: 'position ASC');
    return rows.map(Food.fromMap).toList();
  }

  Future<void> insertFood(Food food) async {
    final db = await _openDatabase();
    await db.insert(
      'foods',
      food.toMap(position: 0),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateFoodPortion(String foodId, int newPortion) async {
    final db = await _openDatabase();
    await db.update(
      'foods',
      {'remainingPortion': newPortion},
      where: 'id = ?',
      whereArgs: [foodId],
    );
  }

  Future<void> deleteFood(String foodId) async {
    final db = await _openDatabase();
    await db.delete('foods', where: 'id = ?', whereArgs: [foodId]);
  }

  Future<void> insertClaim(FoodClaim claim) async {
    final db = await _openDatabase();
    await db.insert(
      'claims',
      claim.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveClaims(List<FoodClaim> claims) async {
    final db = await _openDatabase();
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final claim in claims) {
        batch.insert(
          'claims',
          claim.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<FoodClaim>> getClaims() async {
    final db = await _openDatabase();
    final rows = await db.query('claims', orderBy: 'claimedAt DESC');
    return rows.map(FoodClaim.fromMap).toList();
  }

  Future<void> insertNotification(AppNotification notification) async {
    final db = await _openDatabase();
    await db.insert(
      'notifications',
      notification.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveNotifications(List<AppNotification> notifications) async {
    final db = await _openDatabase();
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final notification in notifications) {
        batch.insert(
          'notifications',
          notification.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<AppNotification>> getNotifications() async {
    final db = await _openDatabase();
    final rows = await db.query('notifications', orderBy: 'createdAt DESC');
    return rows.map(AppNotification.fromMap).toList();
  }

  Future<void> markAllNotificationsRead() async {
    final db = await _openDatabase();
    await db.update('notifications', {'isRead': 1});
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}

Future<void> saveFoods(FoodResponse response) async {
  final db = FoodDb();
  try {
    await db.saveFoods(response.foods);
  } finally {
    await db.close();
  }
}
