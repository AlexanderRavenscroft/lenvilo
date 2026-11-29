import 'package:admin/features/promo_codes/promo_codes_repository.dart';

sealed class PromoCodesState {
  const PromoCodesState();
}

final class PromoCodesInitial extends PromoCodesState {
  const PromoCodesInitial();
}

final class PromoCodesLoading extends PromoCodesState {
  const PromoCodesLoading();
}

final class PromoCodesLoadFailed extends PromoCodesState {
  const PromoCodesLoadFailed();
}

final class PromoCodesLoaded extends PromoCodesState {
  final PromoCodesCatalog catalog;

  const PromoCodesLoaded(this.catalog);
}

final class PromoCodesSaving extends PromoCodesState {
  final PromoCodesCatalog catalog;

  const PromoCodesSaving(this.catalog);
}

final class PromoCodesRemoving extends PromoCodesState {
  final PromoCodesCatalog catalog;

  const PromoCodesRemoving(this.catalog);
}
