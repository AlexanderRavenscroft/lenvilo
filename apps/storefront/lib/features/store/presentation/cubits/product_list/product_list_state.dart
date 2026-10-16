part of 'product_list_cubit.dart';

@immutable
sealed class ProductListState {
  const ProductListState();
}

final class ProductListInitial extends ProductListState {
	const ProductListInitial();
}

final class ProductListLoading extends ProductListState {
  const ProductListLoading();
}

final class ProductListLoaded extends ProductListState {
  final List<Product> products;

  const ProductListLoaded(this.products);
}

final class ProductListFailure extends ProductListState {
  final StoreExceptionCode code;

  const ProductListFailure(this.code);
}
