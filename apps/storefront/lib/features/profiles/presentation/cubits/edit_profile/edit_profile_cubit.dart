import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/profiles/domain/profile_exception.dart';
import 'package:storefront/features/profiles/domain/profile_repository.dart';
import 'package:storefront/features/profiles/domain/user_profile.dart';
import 'package:lenvilo_logging/lenvilo_logging.dart';

part 'edit_profile_state.dart';

class EditProfileCubit extends Cubit<EditProfileState> {
  final ProfileRepository _profileRepository;
  final String _userId;

  EditProfileCubit({required this._profileRepository, required this._userId})
    : super(const EditProfileInitial());

  Future<void> editFullName({required String fullName}) async {
    if (isClosed || state is EditProfileSaving || state is EditProfileSuccess) {
      return;
    }

    emit(const EditProfileSaving());

    try {
      final profile = await _profileRepository.updateFullName(
        userId: _userId,
        fullName: fullName,
      );
      if (!isClosed) emit(EditProfileSuccess(profile));
    } on ProfileException catch (exception) {
      if (!isClosed) emit(EditProfileFailure(exception.code));
    } catch (error, stackTrace) {
      log.e(
        'Unexpected profile save failure',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) {
        emit(const EditProfileFailure(ProfileExceptionCode.unknown));
      }
    }
  }

  Future<void> editGender({required ProfileGender gender}) async {
    if (isClosed || state is EditProfileSaving || state is EditProfileSuccess) {
      return;
    }

    emit(const EditProfileSaving());

    try {
      final profile = await _profileRepository.updateGender(
        userId: _userId,
        gender: gender,
      );
      if (!isClosed) emit(EditProfileSuccess(profile));
    } on ProfileException catch (exception) {
      if (!isClosed) emit(EditProfileFailure(exception.code));
    } catch (error, stackTrace) {
      log.e(
        'Unexpected gender save failure',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) {
        emit(const EditProfileFailure(ProfileExceptionCode.unknown));
      }
    }
  }
}
