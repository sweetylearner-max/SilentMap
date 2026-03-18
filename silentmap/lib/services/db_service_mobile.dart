import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/signal_point.dart';

// Mobile (Android/iOS): sqflite implementation
class DbServiceImpl {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'silentmap.db');
    return openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE signal_points (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          lat REAL, lng REAL,
          dbm INTEGER, network TEXT,
          timestamp INTEGER
        )
      ''');
    });
  }

  static Future<void> insertPoint(SignalPoint p) async {
    final d = await db;
    await d.insert('signal_points', p.toMap());
  }

  static Future<List<SignalPoint>> getAllPoints() async {
    final d = await db;
    final rows = await d.query('signal_points', orderBy: 'timestamp DESC');
    return rows.map(SignalPoint.fromMap).toList();
  }

  static Future<List<SignalPoint>> getPointsInBounds(
      double minLat, double maxLat, double minLng, double maxLng) async {
    final d = await db;
    final rows = await d.query(
      'signal_points',
      where: 'lat BETWEEN ? AND ? AND lng BETWEEN ? AND ?',
      whereArgs: [minLat, maxLat, minLng, maxLng],
    );
    return rows.map(SignalPoint.fromMap).toList();
  }

  static Future<void> clearAll() async {
    final d = await db;
    await d.delete('signal_points');
  }

  static Future<int> getCount() async {
    final d = await db;
    final result = await d.rawQuery('SELECT COUNT(*) as c FROM signal_points');
    return result.first['c'] as int;
  }
}
