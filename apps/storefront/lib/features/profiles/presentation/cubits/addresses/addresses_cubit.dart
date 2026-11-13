import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/profile_exception.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/utils/app_logger.dart';

part 'addresses_state.dart';

class AddressesCubit extends Cubit<AddressesState> {
  final AddressRepository _addressRepository;
  final String _userId;

  AddressesCubit({required this._addressRepository, required this._userId})
    : super(AddressesState());

  Future<void> loadAddresses() async {
    if (isClosed || state.isLoading || state.isSaving) return;
    emit(AddressesState(addresses: state.addresses, isLoading: true));
    try {
      final addresses = await _addressRepository.getAddresses(_userId);
      if (!isClosed) emit(AddressesState(addresses: addresses));
    } on ProfileException catch (exception) {
      _emitFailure(exception.code);
    } catch (error, stackTrace) {
      log.e(
        'Unexpected address load failure',
        error: error,
        stackTrace: stackTrace,
      );
      _emitFailure(ProfileExceptionCode.unknown);
    }
  }

  Future<void> saveAddress(UserAddress address) async {
    if (isClosed ||
        state.isLoading ||
        state.isSaving ||
        state.savedAddress != null) {
      return;
    }
    emit(AddressesState(addresses: state.addresses, isSaving: true));
    try {
      final saved = await _addressRepository.saveAddress(
        userId: _userId,
        address: address,
      );
      if (isClosed) return;
      final exists = state.addresses.any((item) => item.id == saved.id);
      emit(
        AddressesState(
          addresses: [
            for (final item in state.addresses)
              if (item.id == saved.id) saved else item,
            if (!exists) saved,
          ],
          savedAddress: saved,
        ),
      );
    } on ProfileException catch (exception) {
      _emitFailure(exception.code);
    } catch (error, stackTrace) {
      log.e(
        'Unexpected address save failure',
        error: error,
        stackTrace: stackTrace,
      );
      _emitFailure(ProfileExceptionCode.unknown);
    }
  }

  void _emitFailure(ProfileExceptionCode code) {
    if (!isClosed) {
      emit(AddressesState(addresses: state.addresses, error: code));
    }
  }
}
