import 'package:admin/features/orders/order.dart';
import 'package:admin/features/orders/widgets/order_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('saves only when fulfillment differs from the current status', (
    tester,
  ) async {
    final savedStatuses = <FulfillmentStatus>[];
    final order = Order(
      id: 42,
      userId: null,
      stripePaymentIntentId: 'pi_test',
      items: const [],
      shippingAddress: const OrderShippingAddress(
        recipientName: 'Sam Rivera',
        phoneNumber: '555-0102',
        addressLine1: '80 Oak Avenue',
        addressLine2: null,
        city: 'Dallas',
        state: 'TX',
        postalCode: '75201',
        countryCode: 'US',
      ),
      subtotalMinor: 0,
      couponCode: null,
      discountMinor: 0,
      shippingMinor: 0,
      taxMinor: 0,
      totalMinor: 0,
      currency: 'USD',
      createdAt: DateTime.utc(2025, 1, 1),
      paidAt: DateTime.utc(2025, 1, 1, 1),
      fulfillmentStatus: FulfillmentStatus.processing,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: OrderEditor(
              order: order,
              saving: false,
              onSave: savedStatuses.add,
              onCancel: () {},
            ),
          ),
        ),
      ),
    );
    final dropdown = find.byType(DropdownButtonFormField<FulfillmentStatus>);
    final save = find.widgetWithText(FilledButton, 'Save changes');

    Future<void> selectStatus(FulfillmentStatus status) async {
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text(status.label).last);
      await tester.pumpAndSettle();
    }

    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await selectStatus(FulfillmentStatus.newOrder);
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
    await selectStatus(FulfillmentStatus.processing);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await selectStatus(FulfillmentStatus.completed);
    expect(savedStatuses, isEmpty);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(savedStatuses, [FulfillmentStatus.completed]);
  });
}
