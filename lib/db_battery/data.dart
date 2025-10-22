import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import 'battery_info_entity.dart';

class DB extends GetxService {
  static Database? _db;
  static const String _tableName = 'battery_info';

  Future<DB> init() async {
    await open();
    return this;
  }

  Future<void> open() async {
    if (_db != null) return;

    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, 'battery.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE battery_info (
            device_model TEXT PRIMARY KEY,
            design_capacity INTEGER,
            current_capacity INTEGER,
            cycle_count INTEGER,
            dual_battery_enabled INTEGER
          )
        ''');
      },
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<int> insertBatteryInfo(BatteryInfoEntity batteryInfo) async {
    if (_db == null) await open();
    try {
      return await _db!.insert(
        _tableName,
        batteryInfo.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('Error inserting battery info: $e');
      rethrow;
    }
  }

  Future<BatteryInfoEntity?> getBatteryInfoByModel(String deviceModel) async {
    if (_db == null) await open();
    try {
      final List<Map<String, dynamic>> maps = await _db!.query(
        _tableName,
        where: 'device_model = ?',
        whereArgs: [deviceModel],
      );

      if (maps.isNotEmpty) {
        return BatteryInfoEntity.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting battery info by model: $e');
      rethrow;
    }
  }

  Future<List<BatteryInfoEntity>> getAllBatteryInfo() async {
    if (_db == null) await open();
    try {
      final List<Map<String, dynamic>> maps = await _db!.query(_tableName);
      return List.generate(maps.length, (i) {
        return BatteryInfoEntity.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error getting all battery info: $e');
      rethrow;
    }
  }

  Future<int> updateBatteryInfo(BatteryInfoEntity batteryInfo) async {
    if (_db == null) await open();
    try {
      return await _db!.update(
        _tableName,
        batteryInfo.toMap(),
        where: 'device_model = ?',
        whereArgs: [batteryInfo.deviceModel],
      );
    } catch (e) {
      print('Error updating battery info: $e');
      rethrow;
    }
  }

  Future<int> deleteBatteryInfoByModel(String deviceModel) async {
    if (_db == null) await open();
    try {
      return await _db!.delete(
        _tableName,
        where: 'device_model = ?',
        whereArgs: [deviceModel],
      );
    } catch (e) {
      print('Error deleting battery info: $e');
      rethrow;
    }
  }

  Future<int> deleteAllBatteryInfo() async {
    if (_db == null) await open();
    try {
      return await _db!.delete(_tableName);
    } catch (e) {
      print('Error deleting all battery info: $e');
      rethrow;
    }
  }

  Future<List<BatteryInfoEntity>> getBatteryInfoByCondition({
    int? minDesignCapacity,
    int? maxDesignCapacity,
    int? minCurrentCapacity,
    int? maxCurrentCapacity,
    int? minCycleCount,
    int? maxCycleCount,
    bool? dualBatteryEnabled,
  }) async {
    if (_db == null) await open();
    try {
      String whereClause = '';
      List<dynamic> whereArgs = [];

      if (minDesignCapacity != null) {
        whereClause += 'design_capacity >= ?';
        whereArgs.add(minDesignCapacity);
      }

      if (maxDesignCapacity != null) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'design_capacity <= ?';
        whereArgs.add(maxDesignCapacity);
      }

      if (minCurrentCapacity != null) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'current_capacity >= ?';
        whereArgs.add(minCurrentCapacity);
      }

      if (maxCurrentCapacity != null) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'current_capacity <= ?';
        whereArgs.add(maxCurrentCapacity);
      }

      if (minCycleCount != null) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'cycle_count >= ?';
        whereArgs.add(minCycleCount);
      }

      if (maxCycleCount != null) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'cycle_count <= ?';
        whereArgs.add(maxCycleCount);
      }

      if (dualBatteryEnabled != null) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'dual_battery_enabled = ?';
        whereArgs.add(dualBatteryEnabled ? 1 : 0);
      }

      final List<Map<String, dynamic>> maps = await _db!.query(
        _tableName,
        where: whereClause.isEmpty ? null : whereClause,
        whereArgs: whereArgs.isEmpty ? null : whereArgs,
      );

      return List.generate(maps.length, (i) {
        return BatteryInfoEntity.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error getting battery info by condition: $e');
      rethrow;
    }
  }

  // 检查电池信息是否存在
  Future<bool> existsBatteryInfo(String deviceModel) async {
    if (_db == null) await open();
    try {
      final List<Map<String, dynamic>> maps = await _db!.query(
        _tableName,
        where: 'device_model = ?',
        whereArgs: [deviceModel],
        limit: 1,
      );
      return maps.isNotEmpty;
    } catch (e) {
      print('Error checking if battery info exists: $e');
      rethrow;
    }
  }

  // 获取电池信息总数
  Future<int> getBatteryInfoCount() async {
    if (_db == null) await open();
    try {
      final result = await _db!.rawQuery('SELECT COUNT(*) FROM $_tableName');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      print('Error getting battery info count: $e');
      rethrow;
    }
  }
}
