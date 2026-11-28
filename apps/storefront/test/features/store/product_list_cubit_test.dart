import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Product;
import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/features/store/presentation/cubits/product_list/product_list_cubit.dart';

import '../../support/fake_store_repository.dart';
import '../../support/shop_fixtures.dart';

void main() {
  late FakeStoreRepository repository;
  late ProductListCubit cubit;
  final firstProduct = makeProduct();
  final secondProduct = makeProduct(id: 2);

  setUp(() {
    repository = FakeStoreRepository()
      ..onCatalog = (_, _) async => [firstProduct, secondProduct];
    cubit = ProductListCubit(storeRepository: repository);
    addTearDown(cubit.close);
  });

  group('ProductListCubit', () {
    test(
      'loads the unfiltered catalog and exposes loading until it resolves',
      () async {
        final response = Completer<List<Product>>();
        repository.onCatalog = (_, _) => response.future;

        final pending = cubit.loadProducts();
        expect(cubit.state, isA<ProductListLoading>());
        expect(repository.catalogRequests, [(null, '')]);
        response.complete([firstProduct, secondProduct]);
        await pending;

        expect((cubit.state as ProductListLoaded).products, [
          firstProduct,
          secondProduct,
        ]);
      },
    );

    test(
      'switches categories and can return to the unfiltered catalog',
      () async {
        repository.onCatalog = (categoryId, _) async =>
            categoryId == 2 ? [secondProduct] : [firstProduct, secondProduct];

        await cubit.selectCategory(2);
        expect(cubit.state.selectedCategoryId, 2);
        expect((cubit.state as ProductListLoaded).products, [secondProduct]);

        await cubit.selectCategory(null);
        expect(repository.catalogRequests, [(2, ''), (null, '')]);
        expect(cubit.state.selectedCategoryId, isNull);
        expect((cubit.state as ProductListLoaded).products, [
          firstProduct,
          secondProduct,
        ]);
      },
    );

    test(
      'selecting the active category again does not fetch it twice',
      () async {
        await cubit.selectCategory(2);

        await cubit.selectCategory(2);

        expect(repository.catalogRequests, [(2, '')]);
      },
    );

    test(
      'debounces typing and trims the query within the active category',
      () async {
        await cubit.selectCategory(2);
        repository.onCatalog = (_, query) async =>
            query == 'boots' ? [secondProduct] : [];
        final result = cubit.stream.firstWhere(
          (state) => state is ProductListLoaded,
        );

        cubit.searchProducts('bo');
        cubit.searchProducts('  boots  ');
        expect(cubit.state, isA<ProductListLoading>());
        expect(repository.catalogRequests, [(2, '')]);
        final loaded = await result.timeout(
          const Duration(seconds: 2),
        ) as ProductListLoaded;

        expect(repository.catalogRequests, [(2, ''), (2, 'boots')]);
        expect(loaded.searchQuery, 'boots');
        expect(loaded.selectedCategoryId, 2);
        expect(loaded.products, [secondProduct]);
      },
    );

    test(
      'retries a failed request with the same category and search query',
      () async {
        repository.onCatalog = (_, _) async =>
            throw const StoreException(StoreExceptionCode.network);
        cubit.searchProducts('boots');

        // Selecting a category submits the active query immediately.
        await cubit.selectCategory(2);

        expect(
          cubit.state,
          isA<ProductListFailure>()
              .having((state) => state.code, 'code', StoreExceptionCode.network)
              .having((state) => state.selectedCategoryId, 'category', 2)
              .having((state) => state.searchQuery, 'query', 'boots'),
        );
        repository.onCatalog = (_, _) async => [secondProduct];
        await cubit.loadProducts();

        expect(repository.catalogRequests, [(2, 'boots'), (2, 'boots')]);
        expect((cubit.state as ProductListLoaded).products, [secondProduct]);
      },
    );

    test('loading latest products resets the catalog filters', () async {
      await cubit.selectCategory(2);
      cubit.searchProducts('boots');
      repository.onLatest = () async => [firstProduct];

      await cubit.loadLatestProducts();

      expect(repository.latestRequests, 1);
      expect(repository.catalogRequests, [(2, '')]);
      expect(
        cubit.state,
        isA<ProductListLoaded>()
            .having((state) => state.products, 'products', [firstProduct])
            .having((state) => state.selectedCategoryId, 'category', isNull)
            .having((state) => state.searchQuery, 'query', isEmpty),
      );
    });
  });
}
