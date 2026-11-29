class Coupon {
  static final _codePattern = RegExp(r'^[a-z0-9_-]{1,64}$');

  final String code;
  final int productId;
  final int discountPercentage;

  const Coupon({
    required this.code,
    required this.productId,
    required this.discountPercentage,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) => Coupon(
    code: json['code'] as String,
    productId: json['product_id'] as int,
    discountPercentage: json['discount_percentage'] as int,
  );

  static String? parseCode(String input) {
    final code = input.trim().toLowerCase();
    return _codePattern.hasMatch(code) ? code : null;
  }
}
