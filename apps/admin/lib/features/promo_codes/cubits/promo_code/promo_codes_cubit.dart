import 'package:admin/features/promo_codes/cubits/promo_code/promo_codes_state.dart';
import 'package:admin/features/promo_codes/promo_codes_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class PromoCodesCubit extends Cubit<PromoCodesState> {
  final PromoCodesRepository _repository;

  PromoCodesCubit(this._repository) : super(const PromoCodesInitial());

  Future<void> load() async {
    if (state is! PromoCodesInitial && state is! PromoCodesLoadFailed) return;
    emit(const PromoCodesLoading());
    try {
      final catalog = await _repository.load();
      if (!isClosed) emit(PromoCodesLoaded(catalog));
    } catch (error, stackTrace) {
      log.e('Could not load promo codes', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(const PromoCodesLoadFailed());
    }
  }

  Future<Coupon?> save(Coupon coupon, {String? previousCode}) async {
    final previous = state;
    if (previous is! PromoCodesLoaded) return null;
    final catalog = previous.catalog;
    emit(PromoCodesSaving(catalog));
    try {
      final saved = await _repository.save(coupon, previousCode: previousCode);
      if (!isClosed) {
        final coupons = [
          for (final existing in catalog.coupons)
            if (existing.code != previousCode && existing.code != saved.code)
              existing,
          saved,
        ]..sort((a, b) => a.code.compareTo(b.code));
        emit(
          PromoCodesLoaded((
            coupons: List<Coupon>.unmodifiable(coupons),
            products: catalog.products,
          )),
        );
      }
      return saved;
    } catch (error, stackTrace) {
      log.e(
        'Could not save the promo code',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(previous);
      rethrow;
    }
  }

  Future<bool> remove(String code) async {
    final previous = state;
    if (previous is! PromoCodesLoaded) return false;
    final catalog = previous.catalog;
    emit(PromoCodesRemoving(catalog));
    try {
      await _repository.remove(code);
      if (!isClosed) {
        emit(
          PromoCodesLoaded((
            coupons: List<Coupon>.unmodifiable(
              catalog.coupons.where((coupon) => coupon.code != code),
            ),
            products: catalog.products,
          )),
        );
      }
      return true;
    } catch (error, stackTrace) {
      log.e(
        'Could not remove the promo code',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(previous);
      rethrow;
    }
  }
}
