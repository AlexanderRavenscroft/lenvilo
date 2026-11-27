import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:storefront/features/cart/domain/cart_exception.dart';
import 'package:storefront/features/cart/domain/payment_exception.dart';
import 'package:storefront/features/cart/domain/payment_repository.dart';
import 'package:storefront/features/cart/domain/payment_result.dart';
import 'package:storefront/features/cart/presentation/cubits/checkout/checkout_cubit.dart';

import '../../support/fake_cart_repository.dart';
import '../../support/shop_fixtures.dart';

void main() {
  late FakeCartRepository cart;
  late _FakePaymentRepository payment;
  late CheckoutCubit cubit;
  final items = [fullPriceItem, otherItem];

  setUp(() {
    cart = FakeCartRepository()
      ..onCouponLookup = (code) async =>
          code == productCoupon.code ? productCoupon : null;
    payment = _FakePaymentRepository();
    cubit = CheckoutCubit(paymentRepository: payment, cartRepository: cart);
    addTearDown(cubit.close);
  });

  group('CheckoutCubit coupons', () {
    test(
      'applies an eligible coupon and preserves the shipping address',
      () async {
        cubit.selectAddress(shippingAddress);

        await cubit.applyCoupon('SAVE25', items);

        expect(cart.couponLookups, ['SAVE25']);
        expect(
          cubit.state,
          isA<CheckoutReady>()
              .having((state) => state.address, 'address', shippingAddress)
              .having((state) => state.coupon, 'coupon', productCoupon),
        );
      },
    );

    test('an invalid replacement code preserves the previous coupon', () async {
      await cubit.applyCoupon('SAVE25', items);

      await cubit.applyCoupon('EXPIRED', items);

      expect(
        cubit.state,
        isA<CheckoutFailure>()
            .having(
              (state) => state.reason,
              'reason',
              CheckoutValidationCode.invalidCoupon,
            )
            .having((state) => state.coupon, 'coupon', productCoupon),
      );
    });

    test('rejects a valid coupon when its product is absent', () async {
      await cubit.applyCoupon('SAVE25', [otherItem]);

      expect(
        cubit.state,
        isA<CheckoutFailure>()
            .having(
              (state) => state.reason,
              'reason',
              CheckoutValidationCode.couponProductMissing,
            )
            .having((state) => state.coupon, 'coupon', isNull),
      );
    });

    test('reports a coupon lookup failure and keeps the address', () async {
      cubit.selectAddress(shippingAddress);
      cart.onCouponLookup = (_) async =>
          throw const CartException(CartExceptionCode.network);

      await cubit.applyCoupon('SAVE25', items);

      expect(
        cubit.state,
        isA<CheckoutFailure>()
						.having(
							(state) => state.reason,
							'reason',
							isA<CartException>().having(
								(error) => error.code,
								'code',
								CartExceptionCode.network,
							),
						)
            .having((state) => state.address, 'address', shippingAddress),
      );
    });

    test(
      'removing a coupon restores the undiscounted payment amount',
      () async {
        cubit.selectAddress(shippingAddress);
        await cubit.applyCoupon('SAVE25', items);

        cubit.removeCoupon();
        await cubit.pay(items);

        expect(payment.requests, [(3791, shippingAddress.id, null)]);
        expect(cubit.state.address, shippingAddress);
      },
    );
  });

  group('CheckoutCubit payments', () {
    test('blocks payment without a shipping address', () async {
      await cubit.pay(items);

      expect(payment.requests, isEmpty);
      expect(
        cubit.state,
        isA<CheckoutFailure>().having(
          (state) => state.reason,
          'reason',
          CheckoutValidationCode.missingShippingAddress,
        ),
      );
    });

    test(
      'clears the coupon and blocks payment when its product was removed',
      () async {
        cubit.selectAddress(shippingAddress);
        await cubit.applyCoupon('SAVE25', items);

        await cubit.pay([otherItem]);

        expect(payment.requests, isEmpty);
        expect(
          cubit.state,
          isA<CheckoutFailure>()
              .having(
                (state) => state.reason,
                'reason',
                CheckoutValidationCode.couponProductRemoved,
              )
              .having((state) => state.coupon, 'coupon', isNull),
        );
      },
    );

    test(
      'charges the calculated amount and snapshots cart lines for the receipt',
      () async {
        final response = Completer<PaymentResult?>();
        payment.response = response.future;
        cubit.selectAddress(shippingAddress);
        await cubit.applyCoupon('SAVE25', items);
        final cartAtPayment = [...items];

        final pending = cubit.pay(cartAtPayment);
        expect(cubit.state, isA<CheckoutPreparingPayment>());
        expect(payment.requests, [(3089, shippingAddress.id, 'SAVE25')]);
        payment.sheetReady!();
        expect(cubit.state, isA<CheckoutAwaitingPayment>());
        cartAtPayment.clear();
        response.complete(
          const PaymentResult(
            id: 'payment-1',
            amountMinor: 3089,
            currency: 'usd',
          ),
        );
        await pending;

        final receipt = (cubit.state as CheckoutSuccess).receipt;
        expect(receipt.paymentId, 'payment-1');
        expect(receipt.currency, 'usd');
        expect(receipt.items, items);
        expect(receipt.shippingAddress, shippingAddress);
        expect(receipt.totalMinor, 3089);
        expect(receipt.couponCode, 'SAVE25');
        expect(receipt.discountMinor, 650);
        expect(receipt.taxMinor, 192);
        expect(receipt.shippingMinor, 499);
      },
    );

    test(
      'ignores a second payment and preserves checkout when cancelled',
      () async {
        final response = Completer<PaymentResult?>();
        payment.response = response.future;
        cubit.selectAddress(shippingAddress);
        await cubit.applyCoupon('SAVE25', items);

        final pending = cubit.pay(items);
        final duplicate = cubit.pay(items);
        response.complete(null);
        await duplicate;
        await pending;

        expect(payment.requests, [(3089, shippingAddress.id, 'SAVE25')]);
        expect(
          cubit.state,
          isA<CheckoutReady>()
              .having((state) => state.address, 'address', shippingAddress)
              .having((state) => state.coupon, 'coupon', productCoupon),
        );
      },
    );

    test(
      'exposes a payment total mismatch and retains checkout details',
      () async {
        final response = Completer<PaymentResult?>();
        payment.response = response.future;
        cubit.selectAddress(shippingAddress);
        await cubit.applyCoupon('SAVE25', items);

        final pending = cubit.pay(items);
        response.completeError(
          const PaymentException(PaymentExceptionCode.cartTotalChanged),
        );
        await pending;

        expect(
          cubit.state,
          isA<CheckoutFailure>()
              .having(
								(state) => state.reason,
								'reason',
								isA<PaymentException>().having(
									(error) => error.code,
									'code',
									PaymentExceptionCode.cartTotalChanged,
								),
              )
              .having((state) => state.address, 'address', shippingAddress)
              .having((state) => state.coupon, 'coupon', productCoupon),
        );
      },
    );
  });
}

class _FakePaymentRepository implements PaymentRepository {
  final requests = <(int, String, String?)>[];
  Future<PaymentResult?>? response;
  void Function()? sheetReady;

  @override
  Future<PaymentResult?> pay({
    required int expectedAmountMinor,
    required String addressId,
    String? couponCode,
    void Function()? onPaymentSheetReady,
  }) async {
    requests.add((expectedAmountMinor, addressId, couponCode));
    sheetReady = onPaymentSheetReady;
    return await response;
  }
}
