import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/profile_exception.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/features/profiles/presentation/cubits/addresses/addresses_cubit.dart';
import 'package:storefront/features/profiles/presentation/widgets/address_selection_sheet.dart';
import 'package:storefront/l10n/app_localizations.dart';

import '../../support/shop_fixtures.dart';

const _secondAddress = UserAddress(
  id: 'address-2',
  recipientName: 'Sam Rivera',
  phoneNumber: '555-0102',
  addressLine1: '80 Oak Avenue',
  city: 'Dallas',
  state: 'TX',
  postalCode: '75201',
  countryCode: 'US',
);

void main() {
  late _FakeAddressRepository repository;

  setUp(() {
    repository = _FakeAddressRepository()
      ..onLoad = () async => [shippingAddress, _secondAddress];
  });

  Future<void> openSheet(
    WidgetTester tester, {
    String? selectedId,
    ValueChanged<UserAddress?>? onSelected,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                final result = await showModalBottomSheet<UserAddress>(
                  context: context,
                  isScrollControlled: true,
                  sheetAnimationStyle: AnimationStyle.noAnimation,
                  builder: (_) => BlocProvider(
                    create: (_) => AddressesCubit(
                      addressRepository: repository,
                      userId: 'shopper-1',
                    )..loadAddresses(),
                    child: AddressSelectionSheet(selectedId: selectedId),
                  ),
                );
                onSelected?.call(result);
              },
              child: const Text('Choose shipping address'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Choose shipping address'));
    await tester.pump();
  }

  final confirm = find.widgetWithText(FilledButton, 'Select address');

  group('AddressSelectionSheet', () {
    testWidgets('disables confirmation while addresses load', (tester) async {
      final response = Completer<List<UserAddress>>();
      repository.onLoad = () => response.future;

      await openSheet(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      response.complete([shippingAddress]);
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text(shippingAddress.recipientName), findsOneWidget);
      expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    });

    testWidgets('shows an empty-state message and disables confirmation', (
      tester,
    ) async {
      repository.onLoad = () async => [];

      await openSheet(tester);
      await tester.pumpAndSettle();

      expect(
        find.text('No saved addresses yet. Add one in Profile settings.'),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    });

    testWidgets('confirming a preselected address returns that address', (
      tester,
    ) async {
      final selections = <UserAddress?>[];
      await openSheet(
        tester,
        selectedId: _secondAddress.id,
        onSelected: selections.add,
      );
      await tester.pumpAndSettle();

      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(selections, [_secondAddress]);
      expect(confirm, findsNothing);
    });

    testWidgets('a stale selection falls back to the first address', (
      tester,
    ) async {
      final selections = <UserAddress?>[];
      await openSheet(
        tester,
        selectedId: 'deleted-address',
        onSelected: selections.add,
      );
      await tester.pumpAndSettle();

      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(selections, [shippingAddress]);
    });

    testWidgets('returns the address the shopper selects in the list', (
      tester,
    ) async {
      final selections = <UserAddress?>[];
      await openSheet(
        tester,
        selectedId: shippingAddress.id,
        onSelected: selections.add,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(_secondAddress.recipientName));
      await tester.pump();
      expect(selections, isEmpty);
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(selections, [_secondAddress]);
    });

    testWidgets('retry restores selection after a failed load', (tester) async {
      repository.onLoad = () async =>
          throw const ProfileException(ProfileExceptionCode.network);
      await openSheet(tester);
      await tester.pumpAndSettle();
      expect(
        find.text('Check your internet connection and try again.'),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

      repository.onLoad = () async => [shippingAddress];
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(repository.loads, ['shopper-1', 'shopper-1']);
      expect(find.text('Retry'), findsNothing);
      expect(find.text(shippingAddress.recipientName), findsOneWidget);
      expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    });
  });
}

class _FakeAddressRepository extends Fake implements AddressRepository {
  final loads = <String>[];
  late Future<List<UserAddress>> Function() onLoad;

  @override
  Future<List<UserAddress>> getAddresses(String userId) async {
    loads.add(userId);
    return await onLoad();
  }
}
