import 'package:storefront/features/cart/domain/payment_result.dart';

abstract interface class PaymentRepository {
  Future<PaymentResult?> pay({
    required int expectedAmountMinor,
    String? couponCode,
    void Function()? onPaymentSheetReady,
  });
}
