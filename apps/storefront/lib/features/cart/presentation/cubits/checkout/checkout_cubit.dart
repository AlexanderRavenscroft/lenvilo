import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/checkout_receipt.dart';
import 'package:storefront/features/cart/domain/payment_exception.dart';
import 'package:storefront/features/cart/domain/payment_repository.dart';
import 'package:storefront/features/cart/presentation/payment_failure_message_mapper.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/utils/app_logger.dart';

part 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final PaymentRepository _paymentRepository;

  CheckoutCubit({required this._paymentRepository})
    : super(const CheckoutInitial());

  void selectAddress(UserAddress? address) {
    if (isClosed || state.isBusy) return;
    emit(CheckoutInitial(address: address));
  }

  Future<void> pay(List<CartItem> cartItems) async {
    if (isClosed || state.isBusy || cartItems.isEmpty) return;
    final address = switch (state) {
      CheckoutInitial(:final address) => address,
      CheckoutPreparingPayment(:final address) => address,
      CheckoutAwaitingPayment(:final address) => address,
      CheckoutSuccess(:final receipt) => receipt.shippingAddress,
      CheckoutFailure(:final address) => address,
    };
    if (address == null) {
      emit(
        const CheckoutFailure(
          'Add a shipping address in Profile settings before paying.',
        ),
      );
      return;
    }
    final items = List<CartItem>.unmodifiable(cartItems);
    final total = items.fold(0, (sum, item) => sum + item.totalPriceMinor);
    emit(CheckoutPreparingPayment(address: address));
    try {
      final payment = await _paymentRepository.pay(
        amountMinor: total,
        onPaymentSheetReady: () {
          if (!isClosed) emit(CheckoutAwaitingPayment(address: address));
        },
      );
      if (isClosed) return;
      if (payment == null) {
        emit(CheckoutInitial(address: address));
        return;
      }
      emit(
        CheckoutSuccess(
          CheckoutReceipt(
            paymentId: payment.id,
            paidAt: DateTime.now(),
            items: items,
            shippingAddress: address,
            totalMinor: payment.amountMinor,
            currency: payment.currency,
          ),
        ),
      );
    } on PaymentException catch (error) {
      if (!isClosed) {
        emit(
          CheckoutFailure(
            PaymentFailureMessageMapper.forPayment(error.code),
            address: address,
          ),
        );
      }
    } catch (error, stackTrace) {
      log.e(
        'Unexpected checkout failure (${error.runtimeType})',
        stackTrace: stackTrace,
      );
      if (!isClosed) {
        emit(
          CheckoutFailure(
            'Could not complete payment. Please try again.',
            address: address,
          ),
        );
      }
    }
  }
}
