import 'package:admin/features/products/products_repository.dart';

sealed class ProductsState {
  const ProductsState();
}

final class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

final class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

final class ProductsLoadFailed extends ProductsState {
  const ProductsLoadFailed();
}

final class ProductsLoaded extends ProductsState {
  final ProductCatalog catalog;

  const ProductsLoaded(this.catalog);
}

final class ProductsSaving extends ProductsState {
  final ProductCatalog catalog;

  const ProductsSaving(this.catalog);
}

final class ProductsRemoving extends ProductsState {
  final ProductCatalog catalog;

  const ProductsRemoving(this.catalog);
}
