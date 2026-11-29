import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:material_ui/material_ui.dart' as stripe_ui show ThemeMode;
import 'package:storefront/features/cart/domain/payment_exception.dart';
import 'package:storefront/features/cart/domain/payment_repository.dart';
import 'package:storefront/features/cart/domain/payment_result.dart';
import 'package:storefront/theme/app_payment_sheet_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StripePaymentRepository implements PaymentRepository {
  final _supabase = Supabase.instance.client;
  final ThemeData Function() _theme;

  StripePaymentRepository({required this._theme});

  @override
  Future<PaymentResult?> pay({
    required int expectedAmountMinor,
    required String addressId,
    String? couponCode,
    void Function()? onPaymentSheetReady,
  }) async {
    final key = dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';

    final theme = _theme();
    try {
      final response = await _supabase.functions
          .invoke(
            'create-payment',
            body: {
              'amountMinor': expectedAmountMinor,
              'addressId': addressId,
              'couponCode': ?couponCode,
            },
          )
          .timeout(const Duration(seconds: 30));
      final data = response.data as Map<String, dynamic>;
      final result = PaymentResult(
        id: data['id'] as String,
        amountMinor: data['amountMinor'] as int,
        currency: data['currency'] as String,
      );
      if (result.amountMinor != expectedAmountMinor ||
          result.currency != 'usd') {
        throw const PaymentException(PaymentExceptionCode.cartTotalChanged);
      }
      Stripe.publishableKey = key;
      await Stripe.instance.applySettings();
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          merchantDisplayName: 'Lenvilo',
          style: theme.brightness == Brightness.dark
              ? stripe_ui.ThemeMode.dark
              : stripe_ui.ThemeMode.light,
          appearance: AppPaymentSheetTheme.fromTheme(theme),
          paymentIntentClientSecret: data['clientSecret'] as String,
          linkDisplayParams: const LinkDisplayParams(
            linkDisplay: LinkDisplay.never,
          ),
        ),
      );
      onPaymentSheetReady?.call();
      await Stripe.instance.presentPaymentSheet();
      return result;
    } on StripeException catch (error) {
      if (error.error.code == FailureCode.Canceled) return null;
      throw const PaymentException(PaymentExceptionCode.paymentFailed);
    } on FunctionException catch (error) {
      final details = error.details;
      final code = details is Map ? details['code'] : null;
      throw PaymentException(switch (code) {
        'invalidCoupon' => PaymentExceptionCode.invalidCoupon,
        'cartTotalChanged' => PaymentExceptionCode.cartTotalChanged,
        'amountOutOfRange' => PaymentExceptionCode.amountOutOfRange,
        _ => PaymentExceptionCode.startFailed,
      });
    } on TimeoutException {
      throw const PaymentException(PaymentExceptionCode.timeout);
    }
  }
}
