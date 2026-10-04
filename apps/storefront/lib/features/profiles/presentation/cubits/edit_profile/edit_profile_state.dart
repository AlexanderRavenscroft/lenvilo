part of 'edit_profile_cubit.dart';

@immutable
sealed class EditProfileState {
  const EditProfileState();
}

final class EditProfileInitial extends EditProfileState {
  const EditProfileInitial();
}

final class EditProfileSaving extends EditProfileState {
  const EditProfileSaving();
}

final class EditProfileSuccess extends EditProfileState {
  final UserProfile profile;

  const EditProfileSuccess(this.profile);
}

final class EditProfileFailure extends EditProfileState {
  final ProfileExceptionCode code;

  const EditProfileFailure(this.code);
}
