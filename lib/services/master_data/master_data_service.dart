import 'dart:convert';
import 'package:hr_app/data/network/base_api_services.dart';
import 'package:hr_app/data/network/network_api_services.dart';
import 'package:hr_app/model/master_data/master_data.dart';
import 'package:hr_app/models/master_data_cache.dart';
import 'package:hr_app/services/session_manager/session_controller.dart';
import 'package:hr_app/utils/app_url.dart';
import 'master_data_cache_store.dart';
import 'master_data_state.dart';

class MasterDataService {
  MasterDataService({BaseApiServices? api, MasterDataCacheStore? cache})
    : _api = api ?? NetworkApiService(),
      _cache = cache ?? MasterDataCacheStore();

  final BaseApiServices _api;
  final MasterDataCacheStore _cache;

  Future<MasterData?> loadCached() async {
    final userId = SessionController.userId;
    if (userId == null) {
      MasterDataState.current.value = null;
      return null;
    }
    final cached = await _cache.read(userId);
    if (cached == null || cached.companyId != SessionController.companyId) {
      MasterDataState.current.value = null;
      return null;
    }
    final response = jsonDecode(cached.payloadJson) as Map<String, dynamic>;
    final data = MasterData.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
    final valid =
        data.userId == userId &&
        userId == SessionController.userId &&
        data.companyId == SessionController.companyId;
    if (valid) MasterDataState.current.value = data;
    return valid ? data : null;
  }

  Future<MasterData> sync() async {
    final userId = SessionController.userId;
    final companyId = SessionController.companyId;
    if (userId == null) throw StateError('Please login again');
    final response = await _api.getApi(AppUrl.masterDataEndPoint);
    if (response is! Map ||
        response['success'] != true ||
        response['data'] is! Map) {
      throw const FormatException('Could not load company permissions');
    }
    final data = MasterData.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
    if (data.userId != userId ||
        data.companyId != companyId ||
        userId != SessionController.userId ||
        companyId != SessionController.companyId) {
      throw StateError('Session changed. Please login again.');
    }
    final cached = MasterDataCache()
      ..id = userId
      ..companyId = companyId
      ..payloadJson = jsonEncode(response)
      ..syncedAt = DateTime.now().toUtc();
    await _cache.save(cached);
    // Permission consumers use the persisted response, not login defaults.
    final stored = await loadCached();
    if (stored == null) {
      throw StateError('Company permissions could not be saved');
    }
    return stored;
  }
}
