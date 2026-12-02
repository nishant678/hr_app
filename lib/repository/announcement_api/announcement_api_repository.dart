import 'package:hr_app/model/announcement/announcement_model.dart';

abstract class AnnouncementApiRepository {
  Future<List<AnnouncementModel>> getActiveAnnouncements({
    int limit = 50,
    bool forceRefresh = false,
  });
}
