import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Product;
import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/features/store/presentation/cubits/wishlist/wishlist_cubit.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_store_repository.dart';
import '../../support/shop_fixtures.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeStoreRepository repository;
  late WishlistCubit cubit;
  final savedProduct = makeProduct();
  final newProduct = makeProduct(id: 2);

  setUp(() {
    auth = FakeAuthRepository();
    repository = FakeStoreRepository();
    repository.onWishlistLoad = (_) async => [savedProduct];
    repository.onWishlistAdd = () async {};
    repository.onWishlistRemove = () async {};
    cubit = WishlistCubit(storeRepository: repository, authRepository: auth);
    addTearDown(() async {
      await cubit.close();
      await auth.close();
    });
  });

  Future<void> signIn() async {
    final loaded = cubit.stream.firstWhere(
      (state) => state is WishlistLoaded && state.products.isNotEmpty,
    );
    auth.emitUser(shopper);
    await loaded;
  }

  group('WishlistCubit', () {
    test('loads the signed-in shopper’s saved products', () async {
      await signIn();

      expect(repository.wishlistLoads, [shopper.id]);
      expect(cubit.state.products, [savedProduct]);
    });

    test(
      'adds a product for the active shopper and keeps earlier saves',
      () async {
        await signIn();

        expect(await cubit.toggleProduct(newProduct), isNull);

        expect(repository.wishlistAdds, [(shopper.id, newProduct.id)]);
        expect(cubit.state.products, [newProduct, savedProduct]);
      },
    );

    test(
      'removes an already saved product by ID even from another instance',
      () async {
        await signIn();
        final sameProduct = makeProduct(priceMinor: 999);

        expect(await cubit.toggleProduct(sameProduct), isNull);

        expect(repository.wishlistRemovals, [(shopper.id, savedProduct.id)]);
        expect(repository.wishlistAdds, isEmpty);
        expect(cubit.state.products, isEmpty);
      },
    );

    test(
      'preserves saved products after a failed add and allows retry',
      () async {
        await signIn();
        repository.onWishlistAdd = () async =>
            throw const StoreException(StoreExceptionCode.network);

        expect(
          await cubit.toggleProduct(newProduct),
          StoreExceptionCode.network,
        );
        expect(cubit.state, isA<WishlistFailure>());
        expect(cubit.state.products, [savedProduct]);

        repository.onWishlistAdd = () async {};
        expect(await cubit.toggleProduct(newProduct), isNull);
        expect(cubit.state.products, [newProduct, savedProduct]);
      },
    );

    test('ignores a second toggle while the first write is pending', () async {
      await signIn();
      final response = Completer<void>();
      repository.onWishlistAdd = () => response.future;

      final pending = cubit.toggleProduct(newProduct);
      expect(cubit.state, isA<WishlistSaving>());
      expect(cubit.state.products, [savedProduct]);
      final duplicate = cubit.toggleProduct(newProduct);
      response.complete();
      await duplicate;
      await pending;

      expect(repository.wishlistAdds, [(shopper.id, newProduct.id)]);
      expect(cubit.state.products, [newProduct, savedProduct]);
    });

    test('sign-out discards a late load and prevents guest writes', () async {
      final response = Completer<List<Product>>();
      repository.onWishlistLoad = (_) => response.future;
      final loading = cubit.stream.firstWhere(
        (state) => state is WishlistLoading,
      );
      auth.emitUser(shopper);
      await loading;

      final cleared = cubit.stream.firstWhere(
        (state) => state is WishlistLoaded && state.products.isEmpty,
      );
      auth.emitUser(null);
      await cleared;
      response.complete([savedProduct]);
      await Future<void>.delayed(Duration.zero);
      await cubit.toggleProduct(newProduct);

      expect(cubit.state.products, isEmpty);
      expect(repository.wishlistAdds, isEmpty);
      expect(repository.wishlistRemovals, isEmpty);
    });
  });
}
