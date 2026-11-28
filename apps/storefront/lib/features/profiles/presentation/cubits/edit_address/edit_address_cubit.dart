import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/profile_exception.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:lenvilo_logging/lenvilo_logging.dart';

part 'edit_address_state.dart';

class EditAddressCubit extends Cubit<EditAddressState> {
  final AddressRepository _addressRepository;
  final String _userId;

  EditAddressCubit({required this._addressRepository, required this._userId})
    : super(const EditAddressInitial());

  Future<void> saveAddress(UserAddress address) async {
    if (isClosed || state is EditAddressSaving || state is EditAddressSuccess) {
      return;
    }
    emit(const EditAddressSaving());
    try {
      final saved = await _addressRepository.saveAddress(
        userId: _userId,
        address: address,
      );
      if (isClosed) return;
      emit(EditAddressSuccess(saved));
    } on ProfileException catch (exception) {
      if (isClosed) return;
      emit(EditAddressFailure(exception.code));
    } catch (error, stackTrace) {
      log.e(
        'Unexpected address save failure',
        error: error,
        stackTrace: stackTrace,
      );
      if (isClosed) return;
      emit(const EditAddressFailure(ProfileExceptionCode.unknown));
    }
  }
}
