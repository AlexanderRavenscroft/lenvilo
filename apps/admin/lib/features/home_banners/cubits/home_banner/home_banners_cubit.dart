import 'package:admin/features/home_banners/cubits/home_banner/home_banners_state.dart';
import 'package:admin/features/home_banners/home_banner_draft.dart';
import 'package:admin/features/home_banners/home_banners_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show HomeBanner;
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class HomeBannersCubit extends Cubit<HomeBannersState> {
  final HomeBannersRepository _repository;

  HomeBannersCubit(this._repository) : super(const HomeBannersInitial());

  Future<void> load() async {
    if (state is! HomeBannersInitial && state is! HomeBannersLoadFailed) return;
    emit(const HomeBannersLoading());
    try {
      final banners = await _repository.load();
      if (!isClosed) emit(HomeBannersLoaded(banners));
    } catch (error, stackTrace) {
      log.e(
        'Could not load home banners',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(const HomeBannersLoadFailed());
    }
  }

  Future<bool> remove(int id) async {
    final previous = state;
    if (previous is! HomeBannersLoaded) return false;
    emit(HomeBannersRemoving(previous.banners));

    try {
      await _repository.remove(id);
      if (!isClosed) {
        final remaining = List<HomeBanner>.unmodifiable(
          previous.banners.where((banner) => banner.id != id),
        );
        emit(HomeBannersLoaded(remaining));
      }
      return true;
    } catch (error, stackTrace) {
      log.e(
        'Could not remove the banner',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(previous);
      rethrow;
    }
  }

  Future<HomeBanner?> save(HomeBannerDraft draft, {int? id}) async {
    final previous = state;
    if (previous is! HomeBannersLoaded) return null;
    emit(HomeBannersSaving(previous.banners));

    try {
      final banner = await _repository.save(draft, id: id);
      if (!isClosed) {
        emit(
          HomeBannersLoaded(
            List<HomeBanner>.unmodifiable([
              if (id == null) banner,
              for (final existing in previous.banners)
                existing.id == banner.id ? banner : existing,
            ]),
          ),
        );
      }
      return banner;
    } catch (error, stackTrace) {
      log.e(
        'Could not save the home banner',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(previous);
      rethrow;
    }
  }
}
