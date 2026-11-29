enum FulfillmentStatus {
  newOrder('new', 'New'),
  processing('processing', 'Processing'),
  completed('completed', 'Completed');

  final String value;
  final String label;

  const FulfillmentStatus(this.value, this.label);

  static FulfillmentStatus fromJson(String value) =>
      values.firstWhere((status) => status.value == value);
}

final class Order {
  final int id;
  final String? userId;
  final String stripePaymentIntentId;
  final List<OrderItem> items;
  final OrderShippingAddress shippingAddress;
  final int subtotalMinor;
  final String? couponCode;
  final int discountMinor;
  final int shippingMinor;
  final int taxMinor;
  final int totalMinor;
  final String currency;
  final DateTime createdAt;
  final DateTime paidAt;
  final FulfillmentStatus fulfillmentStatus;

  const Order({
    required this.id,
    required this.userId,
    required this.stripePaymentIntentId,
    required this.items,
    required this.shippingAddress,
    required this.subtotalMinor,
    required this.couponCode,
    required this.discountMinor,
    required this.shippingMinor,
    required this.taxMinor,
    required this.totalMinor,
    required this.currency,
    required this.createdAt,
    required this.paidAt,
    required this.fulfillmentStatus,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as int,
    userId: json['user_id'] as String?,
    stripePaymentIntentId: json['stripe_payment_intent_id'] as String,
    items: List<OrderItem>.unmodifiable(
      (json['items'] as List).cast<Map<String, dynamic>>().map(
        OrderItem.fromJson,
      ),
    ),
    shippingAddress: OrderShippingAddress.fromJson(
      json['shipping_address'] as Map<String, dynamic>,
    ),
    subtotalMinor: json['subtotal_minor'] as int,
    couponCode: json['coupon_code'] as String?,
    discountMinor: json['discount_minor'] as int,
    shippingMinor: json['shipping_minor'] as int,
    taxMinor: json['tax_minor'] as int,
    totalMinor: json['total_minor'] as int,
    currency: json['currency'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    paidAt: DateTime.parse(json['paid_at'] as String),
    fulfillmentStatus: FulfillmentStatus.fromJson(
      json['fulfillment_status'] as String,
    ),
  );
}

final class OrderItem {
  final int productId;
  final String name;
  final int quantity;
  final int unitPriceMinor;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitPriceMinor,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['product_id'] as int,
    name: json['name'] as String,
    quantity: json['quantity'] as int,
    unitPriceMinor: json['unit_price_minor'] as int,
  );
}

final class OrderShippingAddress {
  final String recipientName;
  final String phoneNumber;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String? state;
  final String? postalCode;
  final String countryCode;

  const OrderShippingAddress({
    required this.recipientName,
    required this.phoneNumber,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.countryCode,
  });

  factory OrderShippingAddress.fromJson(Map<String, dynamic> json) =>
      OrderShippingAddress(
        recipientName: json['recipient_name'] as String,
        phoneNumber: json['phone_number'] as String,
        addressLine1: json['address_line_1'] as String,
        addressLine2: json['address_line_2'] as String?,
        city: json['city'] as String,
        state: json['state'] as String?,
        postalCode: json['postal_code'] as String?,
        countryCode: json['country_code'] as String,
      );
}
