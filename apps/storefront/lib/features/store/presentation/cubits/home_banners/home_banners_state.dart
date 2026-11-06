part of 'home_banners_cubit.dart';

@immutable
sealed class HomeBannersState {
  const HomeBannersState();
}

final class HomeBannersInitial extends HomeBannersState {
  const HomeBannersInitial();
}

final class HomeBannersLoading extends HomeBannersState {
  const HomeBannersLoading();
}

final class HomeBannersLoaded extends HomeBannersState {
  final List<HomeBanner> banners;

  const HomeBannersLoaded(this.banners);
}

final class HomeBannersFailure extends HomeBannersState {
  final StoreExceptionCode code;

  const HomeBannersFailure(this.code);
}
