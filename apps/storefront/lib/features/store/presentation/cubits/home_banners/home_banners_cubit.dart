import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show HomeBanner;
import 'package:lenvilo_logging/lenvilo_logging.dart';
import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/features/store/domain/store_repository.dart';

part 'home_banners_state.dart';

class HomeBannersCubit extends Cubit<HomeBannersState> {
  final StoreRepository _storeRepository;

  HomeBannersCubit({required this._storeRepository})
    : super(const HomeBannersInitial());

  Future<void> loadBanners() async {
    if (isClosed || state is HomeBannersLoading) return;
    emit(const HomeBannersLoading());

    try {
      final banners = await _storeRepository.getHomeBanners();
      if (isClosed) return;
      emit(HomeBannersLoaded(banners));
    } catch (error, stackTrace) {
      if (isClosed) return;
      if (error is! StoreException) {
        log.e('Home banners load failed', error: error, stackTrace: stackTrace);
      }
      emit(
        HomeBannersFailure(
          error is StoreException ? error.code : StoreExceptionCode.unknown,
        ),
      );
    }
  }
}
