import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:storefront/features/cart/domain/cart_exception.dart';
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/presentation/cubits/cart/cart_cubit.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_cart_repository.dart';
import '../../support/shop_fixtures.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeCartRepository repository;
  late CartCubit cubit;

  setUp(() {
    auth = FakeAuthRepository();
    repository = FakeCartRepository()
      ..onLoad = (_) async => [fullPriceItem, otherItem];
    cubit = CartCubit(authRepository: auth, cartRepository: repository);
    addTearDown(() async {
      await cubit.close();
      await auth.close();
    });
  });

  Future<void> signIn() async {
    final loaded = cubit.stream.firstWhere(
      (state) => state is CartLoaded && !state.isEmpty,
    );
    auth.emitUser(shopper);
    await loaded;
  }

  group('CartCubit', () {
    test(
      'loads the signed-in shopper’s cart and totals quantities and prices',
      () async {
        await signIn();

        expect(repository.loads, [shopper.id]);
        expect(cubit.state.items, [fullPriceItem, otherItem]);
        expect(cubit.state.totalQuantity, 3);
        expect(cubit.state.totalPriceMinor, 3048);
      },
    );

    test(
      'adds a new product using the saved line returned by the repository',
      () async {
        await signIn();
        final newItem = CartItem(product: makeProduct(id: 3), quantity: 1);
        repository.onWrite = (_, _) async => newItem;

        expect(await cubit.addProduct(3), isTrue);

        expect(repository.writes, [(shopper.id, 3, 1)]);
        expect(cubit.state.items, [fullPriceItem, otherItem, newItem]);
      },
    );

    test('adding an existing product updates the original cart line', () async {
      await signIn();
      repository.onWrite = (_, quantity) async =>
          CartItem(product: fullPriceItem.product, quantity: quantity);

      expect(await cubit.addProduct(1, quantity: 3), isTrue);

      expect(repository.writes, [(shopper.id, 1, 5)]);
      expect(cubit.state.items.map((item) => item.product.id), [1, 2]);
      expect(cubit.state.quantityOf(1), 5);
    });

    test(
      'quantity zero removes the line and preserves the other products',
      () async {
        await signIn();
        repository.onRemove = () async {};

        expect(await cubit.setQuantity(1, 0), isTrue);

        expect(repository.writes, isEmpty);
        expect(repository.removals.single.$1, shopper.id);
        expect(repository.removals.single.$2, [1]);
        expect(cubit.state.items, [otherItem]);
      },
    );

    test(
      'a failed quantity change preserves the cart and can be retried',
      () async {
        await signIn();
        repository.onWrite = (_, _) async =>
            throw const CartException(CartExceptionCode.network);

        expect(await cubit.setQuantity(1, 4), isFalse);
        expect(
          cubit.state,
          isA<CartFailure>().having(
            (state) => state.error,
            'error',
            CartExceptionCode.network,
          ),
        );
        expect(cubit.state.items, [fullPriceItem, otherItem]);

        repository.onWrite = (_, quantity) async =>
            CartItem(product: fullPriceItem.product, quantity: quantity);
        expect(await cubit.setQuantity(1, 4), isTrue);
        expect(cubit.state.quantityOf(1), 4);
      },
    );

    test(
      'keeps existing lines visible and rejects another write during a save',
      () async {
        await signIn();
        final response = Completer<CartItem>();
        repository.onWrite = (_, _) => response.future;

        final pending = cubit.setQuantity(1, 3);
        expect(cubit.state, isA<CartSaving>());
        expect(cubit.state.items, [fullPriceItem, otherItem]);
        final duplicate = cubit.setQuantity(2, 4);
        response.complete(
          CartItem(product: fullPriceItem.product, quantity: 3),
        );
        expect(await duplicate, isFalse);
        expect(await pending, isTrue);

        expect(repository.writes, [(shopper.id, 1, 3)]);
        expect(cubit.state.quantityOf(2), 1);
      },
    );

    test(
      'sign-out clears the cart and discards a late save response',
      () async {
        await signIn();
        final response = Completer<CartItem>();
        repository.onWrite = (_, _) => response.future;
        final pending = cubit.setQuantity(1, 3);
        final cleared = cubit.stream.firstWhere(
          (state) => state is CartLoaded && state.isEmpty,
        );

        auth.emitUser(null);
        await cleared;
        response.complete(
          CartItem(product: fullPriceItem.product, quantity: 3),
        );

        expect(await pending, isFalse);
        expect(await cubit.addProduct(2), isFalse);
        expect(repository.writes, [(shopper.id, 1, 3)]);
        expect(cubit.state.items, isEmpty);
      },
    );

    test(
      'switching shoppers discards the previous shopper’s pending load',
      () async {
        final previousLoad = Completer<List<CartItem>>();
        repository.onLoad = (userId) async =>
            userId == shopper.id ? await previousLoad.future : [otherItem];
        final loading = cubit.stream.firstWhere(
          (state) => state is CartLoading,
        );
        auth.emitUser(shopper);
        await loading;

        final newCart = cubit.stream.firstWhere(
          (state) => state.quantityOf(2) == 1,
        );
        auth.emitUser(otherShopper);
        await newCart;
        previousLoad.complete([fullPriceItem]);
        await Future<void>.delayed(Duration.zero);

        expect(repository.loads, [shopper.id, otherShopper.id]);
        expect(cubit.state.items, [otherItem]);
      },
    );

    test(
      'purchase cleanup removes only the products included in the purchase',
      () async {
        await signIn();
        repository.onRemove = () async {};

        expect(await cubit.removePurchasedItems([otherItem]), isTrue);

        expect(repository.removals.single.$1, shopper.id);
        expect(repository.removals.single.$2, [2]);
        expect(cubit.state.items, [fullPriceItem]);
      },
    );
  });
}
