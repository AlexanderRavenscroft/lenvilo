import 'package:lenvilo_catalog/lenvilo_catalog.dart' show HomeBanner;

sealed class HomeBannersState {
  const HomeBannersState();
}

final class HomeBannersInitial extends HomeBannersState {
  const HomeBannersInitial();
}

final class HomeBannersLoading extends HomeBannersState {
  const HomeBannersLoading();
}

final class HomeBannersLoadFailed extends HomeBannersState {
  const HomeBannersLoadFailed();
}

final class HomeBannersLoaded extends HomeBannersState {
  final List<HomeBanner> banners;

  const HomeBannersLoaded(this.banners);
}

final class HomeBannersSaving extends HomeBannersState {
  final List<HomeBanner> banners;

  const HomeBannersSaving(this.banners);
}

final class HomeBannersRemoving extends HomeBannersState {
  final List<HomeBanner> banners;

  const HomeBannersRemoving(this.banners);
}
