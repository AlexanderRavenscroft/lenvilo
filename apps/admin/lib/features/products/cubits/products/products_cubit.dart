import 'package:admin/features/products/cubits/products/products_state.dart';
import 'package:admin/features/products/product_draft.dart';
import 'package:admin/features/products/products_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Product;
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class ProductsCubit extends Cubit<ProductsState> {
  final ProductsRepository _repository;

  ProductsCubit(this._repository) : super(const ProductsInitial());

  Future<void> load() async {
    if (state is! ProductsInitial && state is! ProductsLoadFailed) return;
    emit(const ProductsLoading());
    try {
      final catalog = await _repository.load();
      if (!isClosed) emit(ProductsLoaded(catalog));
    } catch (error, stackTrace) {
      log.e(
        'Could not load the product catalog',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(const ProductsLoadFailed());
    }
  }

  Future<bool> remove(int id) async {
    final previous = state;
    if (previous is! ProductsLoaded) return false;
    final catalog = previous.catalog;
    emit(ProductsRemoving(catalog));

    try {
      await _repository.remove(id);
      if (!isClosed) {
        emit(
          ProductsLoaded((
            products: List<Product>.unmodifiable(
              catalog.products.where((product) => product.id != id),
            ),
            categories: catalog.categories,
            brands: catalog.brands,
          )),
        );
      }
      return true;
    } catch (error, stackTrace) {
      log.e(
        'Could not remove the product',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(previous);
      rethrow;
    }
  }

  Future<Product?> save(ProductDraft draft, {int? id}) async {
    final previous = state;
    if (previous is! ProductsLoaded) return null;
    final catalog = previous.catalog;
    emit(ProductsSaving(catalog));

    try {
      final product = id == null
          ? await _repository.create(draft)
          : await _repository.update(id, draft);
      if (!isClosed) {
        emit(
          ProductsLoaded((
            products: List<Product>.unmodifiable([
              if (id == null) product,
              for (final existing in catalog.products)
                existing.id == product.id ? product : existing,
            ]),
            categories: catalog.categories,
            brands: catalog.brands,
          )),
        );
      }
      return product;
    } catch (error, stackTrace) {
      log.e('Could not save the product', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(previous);
      rethrow;
    }
  }
}
