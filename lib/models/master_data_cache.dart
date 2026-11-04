import 'package:isar/isar.dart';

part 'master_data_cache.g.dart';

/// One master-data API response per signed-in user; other accounts cannot reuse it.
@collection
class MasterDataCache {
  Id id = 0;
  int? companyId;
  String payloadJson = '';
  DateTime syncedAt = DateTime.fromMillisecondsSinceEpoch(0);
}
