import 'package:hr_app/database/isar_db.dart';
import 'package:hr_app/models/master_data_cache.dart';
import 'package:isar/isar.dart';

class MasterDataCacheStore {
  MasterDataCacheStore({Future<Isar> Function()? database})
    : _database = database ?? (() => IsarDb.instance);

  final Future<Isar> Function() _database;

  Future<MasterDataCache?> read(int userId) async =>
      (await _database()).masterDataCaches.get(userId);

  Future<void> save(MasterDataCache response) async {
    final db = await _database();
    await db.writeTxn(() => db.masterDataCaches.put(response));
  }

  Future<void> clearForUser(int? userId) async {
    if (userId == null) return;
    final db = await _database();
    await db.writeTxn(() => db.masterDataCaches.delete(userId));
  }
}
