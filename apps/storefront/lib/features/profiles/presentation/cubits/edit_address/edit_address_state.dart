part of 'edit_address_cubit.dart';

@immutable
sealed class EditAddressState {
  const EditAddressState();
}

final class EditAddressInitial extends EditAddressState {
  const EditAddressInitial();
}

final class EditAddressSaving extends EditAddressState {
  const EditAddressSaving();
}

final class EditAddressSuccess extends EditAddressState {
  final UserAddress address;

  const EditAddressSuccess(this.address);
}

final class EditAddressFailure extends EditAddressState {
  final ProfileExceptionCode code;

  const EditAddressFailure(this.code);
}
