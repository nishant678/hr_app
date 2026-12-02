import 'package:hr_app/data/network/base_api_services.dart';
import 'package:hr_app/data/network/network_api_services.dart';
import 'package:hr_app/model/announcement/announcement_model.dart';
import 'package:hr_app/services/session_manager/session_controller.dart';
import 'package:hr_app/utils/app_url.dart';
import 'announcement_api_repository.dart';

class _CachedAnnouncements {
  const _CachedAnnouncements({
    required this.companyId,
    required this.fetchedAt,
    required this.items,
  });

  final int? companyId;
  final DateTime fetchedAt;
  final List<AnnouncementModel> items;
}

class AnnouncementHttpApiRepository implements AnnouncementApiRepository {
  static final AnnouncementHttpApiRepository _instance =
      AnnouncementHttpApiRepository._internal();

  factory AnnouncementHttpApiRepository() => _instance;

  AnnouncementHttpApiRepository._internal();

  final BaseApiServices _apiServices = NetworkApiService();
  final Map<int, _CachedAnnouncements> _cacheByLimit = {};
  final Map<int, Future<List<AnnouncementModel>>> _inFlightByLimit = {};

  static const Duration _cacheTtl = Duration(seconds: 45);

  @override
  Future<List<AnnouncementModel>> getActiveAnnouncements({
    int limit = 50,
    bool forceRefresh = false,
  }) async {
    final currentCompanyId = SessionController.companyId;
    final cached = _cacheByLimit[limit];

    if (!forceRefresh &&
        cached != null &&
        cached.companyId == currentCompanyId &&
        DateTime.now().difference(cached.fetchedAt) < _cacheTtl) {
      return cached.items;
    }

    if (!forceRefresh && _inFlightByLimit.containsKey(limit)) {
      return _inFlightByLimit[limit]!;
    }

    final future = _fetchFromNetwork(limit, currentCompanyId);
    _inFlightByLimit[limit] = future;

    try {
      return await future;
    } finally {
      _inFlightByLimit.remove(limit);
    }
  }

  Future<List<AnnouncementModel>> _fetchFromNetwork(
    int limit,
    int? companyId,
  ) async {
    final url = '${AppUrl.activeAnnouncementsEndPoint}?limit=$limit';
    final response = await _apiServices.getApi(url);
    if (response is Map && response['data'] is List) {
      final list = (response['data'] as List)
          .whereType<Map>()
          .map((e) => AnnouncementModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);

      _cacheByLimit[limit] = _CachedAnnouncements(
        companyId: companyId,
        fetchedAt: DateTime.now(),
        items: list,
      );
      return list;
    }
    throw Exception('Failed to load company announcements');
  }

  void clearCache() {
    _cacheByLimit.clear();
  }
}
