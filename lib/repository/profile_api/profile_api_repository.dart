import 'package:hr_app/model/user/user_profile_model.dart';

abstract class ProfileApiRepository {
  Future<UserProfileModel> getProfile();
  Future<UserProfileModel> updateProfile(Map<String, String> fields);
  Future<UserProfileModel> updateProfilePhoto(String imagePath);
}
