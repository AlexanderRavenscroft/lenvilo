import 'package:storefront/features/profiles/domain/user_address.dart';

abstract interface class AddressRepository {
  Future<List<UserAddress>> getAddresses(String userId);

  Future<UserAddress> saveAddress({
    required String userId,
    required UserAddress address,
  });

  Future<void> deleteAddress({
    required String userId,
    required String addressId,
  });
}
