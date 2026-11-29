import 'package:admin/features/promo_codes/promo_codes_repository.dart';
import 'package:admin/state/catalog_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class PromoCodesCubit extends Cubit<CatalogState<PromoCodesCatalog>> {
  final PromoCodesRepository _repository;

  PromoCodesCubit(this._repository) : super(const CatalogState.initial());

  Future<void> load() async {
    if (!state.canLoad) return;
    emit(const CatalogState.loading());
    try {
      final catalog = await _repository.load();
      if (!isClosed) emit(CatalogState.ready(catalog));
    } catch (error, stackTrace) {
      log.e('Could not load promo codes', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(const CatalogState.loadFailed());
    }
  }

  Future<Coupon?> save(Coupon coupon, {String? previousCode}) async {
    final previous = state;
    final catalog = previous.readyData;
    if (catalog == null) return null;
    emit(CatalogState.saving(catalog));
    try {
      final saved = await _repository.save(coupon, previousCode: previousCode);
      if (!isClosed) {
        final coupons = [
          for (final existing in catalog.coupons)
            if (existing.code != previousCode && existing.code != saved.code)
              existing,
          saved,
        ];
        emit(
          CatalogState.ready((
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
    final catalog = previous.readyData;
    if (catalog == null) return false;
    emit(CatalogState.removing(catalog));
    try {
      await _repository.remove(code);
      if (!isClosed) {
        emit(
          CatalogState.ready((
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
