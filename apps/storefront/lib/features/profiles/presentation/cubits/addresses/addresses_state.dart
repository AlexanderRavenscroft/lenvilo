part of 'addresses_cubit.dart';

@immutable
final class AddressesState {
  final List<UserAddress> addresses;
  final bool isLoading;
  final bool isSaving;
  final ProfileExceptionCode? error;
  final UserAddress? savedAddress;

  AddressesState({
    List<UserAddress> addresses = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.savedAddress,
  }) : addresses = List.unmodifiable(addresses);
}
