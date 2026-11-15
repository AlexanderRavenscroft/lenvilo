part of 'addresses_cubit.dart';

@immutable
sealed class AddressesState {
  final List<UserAddress> addresses;

  AddressesState({List<UserAddress> addresses = const []})
    : addresses = List.unmodifiable(addresses);
}

final class AddressesLoading extends AddressesState {
  AddressesLoading({super.addresses});
}

final class AddressesLoaded extends AddressesState {
  AddressesLoaded({required super.addresses});
}

final class AddressDeleting extends AddressesState {
  AddressDeleting({required super.addresses});
}

final class AddressesFailure extends AddressesState {
  final ProfileExceptionCode code;

  AddressesFailure(this.code, {super.addresses});
}

final class AddressDeleteFailure extends AddressesState {
  final ProfileExceptionCode code;

  AddressDeleteFailure(this.code, {required super.addresses});
}
