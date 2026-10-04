import 'package:storefront/features/profiles/domain/user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile?> getProfile(String userId);

  Future<UserProfile> updateFullName({
    required String userId,
    required String fullName,
  });

  Future<UserProfile> updateGender({
    required String userId,
    required ProfileGender gender,
  });
}
