import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/profile_exception.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:lenvilo_logging/lenvilo_logging.dart';

part 'addresses_state.dart';

class AddressesCubit extends Cubit<AddressesState> {
  final AddressRepository _addressRepository;
  final String _userId;

  AddressesCubit({required this._addressRepository, required this._userId})
    : super(AddressesLoaded(addresses: const []));

  bool get _isBusy => state is AddressesLoading || state is AddressDeleting;

  Future<void> loadAddresses() async {
    if (isClosed || _isBusy) return;
    final addresses = state.addresses;
    emit(AddressesLoading(addresses: addresses));
    try {
      final loaded = await _addressRepository.getAddresses(_userId);
      if (isClosed) return;
      emit(AddressesLoaded(addresses: loaded));
    } on ProfileException catch (exception) {
      if (isClosed) return;
      emit(AddressesFailure(exception.code, addresses: addresses));
    } catch (error, stackTrace) {
      log.e(
        'Unexpected address load failure',
        error: error,
        stackTrace: stackTrace,
      );
      if (isClosed) return;
      emit(
        AddressesFailure(ProfileExceptionCode.unknown, addresses: addresses),
      );
    }
  }

  Future<void> deleteAddress(String addressId) async {
    if (isClosed || _isBusy) return;
    final addresses = state.addresses;
    emit(AddressDeleting(addresses: addresses));
    try {
      await _addressRepository.deleteAddress(
        userId: _userId,
        addressId: addressId,
      );
      if (isClosed) return;
      emit(
        AddressesLoaded(
          addresses: addresses
              .where((address) => address.id != addressId)
              .toList(),
        ),
      );
    } on ProfileException catch (exception) {
      if (isClosed) return;
      emit(AddressDeleteFailure(exception.code, addresses: addresses));
    } catch (error, stackTrace) {
      log.e(
        'Unexpected address delete failure',
        error: error,
        stackTrace: stackTrace,
      );
      if (isClosed) return;
      emit(
        AddressDeleteFailure(
          ProfileExceptionCode.unknown,
          addresses: addresses,
        ),
      );
    }
  }
}
