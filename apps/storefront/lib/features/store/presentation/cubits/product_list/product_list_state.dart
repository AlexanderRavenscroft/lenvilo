part of 'product_list_cubit.dart';

@immutable
sealed class ProductListState {
  final int? selectedCategoryId;

  const ProductListState({this.selectedCategoryId});
}

final class ProductListInitial extends ProductListState {
  const ProductListInitial();
}

final class ProductListLoading extends ProductListState {
  const ProductListLoading({super.selectedCategoryId});
}

final class ProductListLoaded extends ProductListState {
  final List<Product> products;

  const ProductListLoaded(this.products, {super.selectedCategoryId});
}

final class ProductListFailure extends ProductListState {
  final StoreExceptionCode code;

  const ProductListFailure(this.code, {super.selectedCategoryId});
}
