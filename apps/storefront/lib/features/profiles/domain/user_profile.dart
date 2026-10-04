enum ProfileGender { female, male, other, preferNotToSay }

class UserProfile {
  final String id;
  final String fullName;
  final ProfileGender? gender;

  const UserProfile({required this.id, required this.fullName, this.gender});
}
