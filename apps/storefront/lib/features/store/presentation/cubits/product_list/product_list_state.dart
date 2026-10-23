part of 'product_list_cubit.dart';

@immutable
sealed class ProductListState {
  final int? selectedCategoryId;
  final String searchQuery;

  const ProductListState({this.selectedCategoryId, this.searchQuery = ''});
}

final class ProductListInitial extends ProductListState {
  const ProductListInitial();
}

final class ProductListLoading extends ProductListState {
  const ProductListLoading({super.selectedCategoryId, super.searchQuery});
}

final class ProductListLoaded extends ProductListState {
  final List<Product> products;

  const ProductListLoaded(
    this.products, {
    super.selectedCategoryId,
    super.searchQuery,
  });
}

final class ProductListFailure extends ProductListState {
  final StoreExceptionCode code;

  const ProductListFailure(
    this.code, {
    super.selectedCategoryId,
    super.searchQuery,
  });
}
