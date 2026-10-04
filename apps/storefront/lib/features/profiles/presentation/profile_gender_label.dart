import 'package:storefront/features/profiles/domain/user_profile.dart';

extension ProfileGenderLabel on ProfileGender {
  String get label => switch (this) {
    ProfileGender.female => 'Female',
    ProfileGender.male => 'Male',
    ProfileGender.other => 'Other',
    ProfileGender.preferNotToSay => 'Prefer not to say',
  };
}
