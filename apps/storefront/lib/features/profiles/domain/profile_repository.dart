import 'package:storefront/features/profiles/domain/user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile?> getProfile(String userId);

  Future<UserProfile> updateProfile({
    required String userId,
    required String fullName,
  });
}
