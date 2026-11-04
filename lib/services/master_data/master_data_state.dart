import 'package:flutter/foundation.dart';
import 'package:hr_app/model/master_data/master_data.dart';

/// UI projection of the current user's persisted master data.
class MasterDataState {
  MasterDataState._();
  static final current = ValueNotifier<MasterData?>(null);
}
