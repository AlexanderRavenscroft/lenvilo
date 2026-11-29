import 'package:admin/features/products/product_draft.dart';
import 'package:admin/features/products/products_repository.dart';
import 'package:admin/state/catalog_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Product;
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class ProductsCubit extends Cubit<CatalogState<ProductCatalog>> {
  final ProductsRepository _repository;

  ProductsCubit(this._repository) : super(const CatalogState.initial());

  Future<void> load() async {
    if (!state.canLoad) return;
    emit(const CatalogState.loading());
    try {
      final catalog = await _repository.load();
      if (!isClosed) emit(CatalogState.ready(catalog));
    } catch (error, stackTrace) {
      log.e(
        'Could not load the product catalog',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(const CatalogState.loadFailed());
    }
  }

  Future<bool> remove(int id) async {
    final previous = state;
    final catalog = previous.readyData;
    if (catalog == null) return false;
    emit(CatalogState.removing(catalog));

    try {
      await _repository.remove(id);
      if (!isClosed) {
        emit(
          CatalogState.ready((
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
    final catalog = previous.readyData;
    if (catalog == null) return null;
    emit(CatalogState.saving(catalog));

    try {
      final product = await _repository.save(draft, id: id);
      if (!isClosed) {
        emit(
          CatalogState.ready((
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
