import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Brand;

sealed class BrandsState {
  const BrandsState();
}

final class BrandsInitial extends BrandsState {
  const BrandsInitial();
}

final class BrandsLoading extends BrandsState {
  const BrandsLoading();
}

final class BrandsLoadFailed extends BrandsState {
  const BrandsLoadFailed();
}

final class BrandsLoaded extends BrandsState {
  final List<Brand> brands;

  const BrandsLoaded(this.brands);
}

final class BrandsSaving extends BrandsState {
  final List<Brand> brands;

  const BrandsSaving(this.brands);
}

final class BrandsRemoving extends BrandsState {
  final List<Brand> brands;

  const BrandsRemoving(this.brands);
}
