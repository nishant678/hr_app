import 'dart:convert';
import 'dart:io';
import 'dart:ffi' show Abi;
import 'package:flutter_test/flutter_test.dart';
import 'package:hr_app/data/network/base_api_services.dart';
import 'package:hr_app/models/master_data_cache.dart';
import 'package:hr_app/services/master_data/master_data_cache_store.dart';
import 'package:hr_app/services/master_data/master_data_service.dart';
import 'package:hr_app/services/session_manager/session_controller.dart';
import 'package:isar/isar.dart';

class FakeMasterApi implements BaseApiServices {
  dynamic response;
  Object? failure;
  @override
  Future<dynamic> getApi(String url) async {
    if (failure != null) throw failure!;
    return response;
  }

  @override
  Future<dynamic> postApi(String url, dynamic data) =>
      throw UnimplementedError();
  @override
  Future<dynamic> putApi(String url, dynamic data) =>
      throw UnimplementedError();
  @override
  Future<dynamic> multipartPostApi(
    String url, {
    required String filePath,
    required String fileField,
    Map<String, String>? fields,
  }) => throw UnimplementedError();
}

class MemoryMasterCache extends MasterDataCacheStore {
  final rows = <int, MasterDataCache>{};
  @override
  Future<MasterDataCache?> read(int id) async => rows[id];
  @override
  Future<void> save(MasterDataCache value) async {
    rows[value.id] = value;
  }

  @override
  Future<void> clearForUser(int? id) async {
    rows.remove(id);
  }
}

Map<String, dynamic> payload(
  bool face, {
  int user = 42,
  int company = 7,
  bool task = false,
}) => {
  'success': true,
  'data': {
    'userId': user,
    'companyId': company,
    'companyName': 'Test',
    'attendance': {'enabled': true, 'face_attendense': face},
    'permissions': {'task': task},
  },
};

void main() {
  late FakeMasterApi api;
  late MemoryMasterCache cache;
  late MasterDataService service;
  setUp(() {
    SessionController.userId = 42;
    SessionController.companyId = 7;
    api = FakeMasterApi()..response = payload(false);
    cache = MemoryMasterCache();
    service = MasterDataService(api: api, cache: cache);
  });

  test(
    'sync persists the complete response and reads permissions from cache',
    () async {
      final result = await service.sync();
      expect(result.faceAttendance, isFalse);
      expect(jsonDecode(cache.rows[42]!.payloadJson), api.response);
      expect(cache.rows[42]!.companyId, 7);
      expect(
        await MasterDataService(api: api, cache: cache).loadCached(),
        isNotNull,
      );
    },
  );

  test('a policy change replaces the old disabled permission', () async {
    await service.sync();
    api.response = payload(true);
    expect((await service.sync()).faceAttendance, isTrue);
    expect(cache.rows.length, 1);
  });

  test('task permission is independent of face attendance', () async {
    api.response = payload(false, task: true);
    final data = await service.sync();
    expect(data.faceAttendance, isFalse);
    expect(data.taskEnabled, isTrue);
    api.response = payload(true, task: false);
    final updated = await service.sync();
    expect(updated.faceAttendance, isTrue);
    expect(updated.taskEnabled, isFalse);
  });

  test('another account cannot reuse cached permissions', () async {
    await service.sync();
    SessionController.userId = 99;
    expect(await service.loadCached(), isNull);
  });

  test('a different company response cannot enter the cache', () async {
    api.response = payload(false, company: 99);
    await expectLater(service.sync(), throwsStateError);
    expect(cache.rows, isEmpty);
  });

  test('malformed policy cannot silently disable face verification', () async {
    api.response = {
      'success': true,
      'data': {'userId': 42, 'companyId': 7, 'permissions': {}},
    };
    await expectLater(service.sync(), throwsFormatException);
    expect(cache.rows, isEmpty);
  });

  test(
    'a failed refresh does not authorize attendance using stale cache',
    () async {
      await service.sync();
      api.failure = StateError('offline');
      await expectLater(service.sync(), throwsStateError);
    },
  );

  test('clearing one user preserves other accounts', () async {
    await service.sync();
    cache.rows[99] = MasterDataCache()..id = 99;
    await cache.clearForUser(42);
    expect(cache.rows.keys, [99]);
  });

  test(
    'Isar response survives database reopen and is removed on logout cleanup',
    () async {
      final library = Platform.environment['ISAR_TEST_LIBRARY'];
      if (library == null) return;
      await Isar.initializeIsarCore(libraries: {Abi.windowsX64: library});
      final directory = await Directory.systemTemp.createTemp(
        'hr-master-data-test-',
      );
      var db = await Isar.open(
        [MasterDataCacheSchema],
        directory: directory.path,
        name: 'masterdata',
        inspector: false,
      );
      final store = MasterDataCacheStore(database: () async => db);
      final dbService = MasterDataService(api: api, cache: store);
      await dbService.sync();
      await db.close();
      db = await Isar.open(
        [MasterDataCacheSchema],
        directory: directory.path,
        name: 'masterdata',
        inspector: false,
      );
      expect((await dbService.loadCached())!.faceAttendance, isFalse);
      await store.clearForUser(42);
      expect(await store.read(42), isNull);
      await db.close(deleteFromDisk: true);
    },
    skip: Platform.environment['ISAR_TEST_LIBRARY'] == null,
  );
}
