class UserAddress {
  final String? id;
  final String recipientName;
  final String phoneNumber;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String? state;
  final String? postalCode;
  final String countryCode;

  const UserAddress({
    this.id,
    required this.recipientName,
    required this.phoneNumber,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    this.state,
    this.postalCode,
    required this.countryCode,
  });

  String get formattedAddress => [
    addressLine1,
    addressLine2,
    city,
    state,
    postalCode,
    countryCode,
  ].whereType<String>().where((part) => part.trim().isNotEmpty).join(', ');
}
