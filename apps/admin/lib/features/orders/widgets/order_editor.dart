import 'package:admin/features/orders/order.dart';
import 'package:admin/features/orders/widgets/order_items.dart';
import 'package:admin/theme/app_spacing.dart';
import 'package:admin/utils/money_formatter.dart';
import 'package:admin/widgets/catalog_editor.dart';
import 'package:flutter/material.dart';

class OrderEditor extends StatefulWidget {
  final Order order;
  final bool saving;
  final ValueChanged<FulfillmentStatus> onSave;
  final VoidCallback onCancel;

  const OrderEditor({
    super.key,
    required this.order,
    required this.saving,
    required this.onSave,
    required this.onCancel,
  });

  @override
  State<OrderEditor> createState() => _OrderEditorState();
}

class _OrderEditorState extends State<OrderEditor> {
  final _form = GlobalKey<FormState>();
  late var _status = widget.order.fulfillmentStatus;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final address = order.shippingAddress;
    final locality = [
      address.city,
      address.state,
      address.postalCode,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(', ');
    final addressLines = [
      address.recipientName,
      address.addressLine1,
      address.addressLine2,
      locality,
      address.countryCode,
      address.phoneNumber,
    ].whereType<String>().where((value) => value.trim().isNotEmpty);
    final fulfillment = _OrderSection(
      label: 'Fulfillment status',
      child: DropdownButtonFormField<FulfillmentStatus>(
        initialValue: _status,
        isExpanded: true,
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.all(AppSpacing.md),
        ),
        items: [
          for (final status in FulfillmentStatus.values)
            DropdownMenuItem(value: status, child: Text(status.label)),
        ],
        onChanged: widget.saving
            ? null
            : (status) {
                if (status != null) setState(() => _status = status);
              },
      ),
    );
    final shipping = _OrderSection(
      label: 'Shipping address',
      child: SelectionArea(child: Text(addressLines.join('\n'))),
    );
    return CatalogEditor(
      title: 'Order #${order.id}',
      formKey: _form,
      saving: widget.saving,
      onSave: _status == order.fulfillmentStatus
          ? null
          : () => widget.onSave(_status),
      onCancel: widget.onCancel,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 360) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [fulfillment, shipping],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: constraints.maxWidth * 0.38,
                  child: fulfillment,
                ),
                SizedBox(width: constraints.maxWidth * 0.42, child: shipping),
              ],
            );
          },
        ),
        SelectionArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              _OrderSection(
                label: 'Items',
                child: OrderItems(items: order.items, currency: order.currency),
              ),
              _OrderSection(
                label: 'Totals',
                child: Column(
                  spacing: AppSpacing.xs,
                  children: [
                    _OrderDetailRow('Subtotal', _amount(order.subtotalMinor)),
                    _OrderDetailRow('Coupon code', order.couponCode ?? '—'),
                    _OrderDetailRow('Discount', _amount(order.discountMinor)),
                    _OrderDetailRow('Shipping', _amount(order.shippingMinor)),
                    _OrderDetailRow('Tax', _amount(order.taxMinor)),
                    _OrderDetailRow('Total', _amount(order.totalMinor)),
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: _OrderSection(
                        label: 'Payment and order details',
                        child: Column(
                          spacing: AppSpacing.xs,
                          children: [
                            _OrderDetailRow(
                              'Created',
                              _dateTime(context, order.createdAt),
                            ),
                            _OrderDetailRow(
                              'Paid',
                              _dateTime(context, order.paidAt),
                            ),
                            _OrderDetailRow('Customer ID', order.userId ?? '—'),
                            _OrderDetailRow(
                              'Payment intent',
                              order.stripePaymentIntentId,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _amount(int amountMinor) =>
      MoneyFormatter.withCurrency(amountMinor, widget.order.currency);

  String _dateTime(BuildContext context, DateTime value) {
    final localizations = MaterialLocalizations.of(context);
    final local = value.toLocal();
    final date = localizations.formatCompactDate(local);
    final time = TimeOfDay.fromDateTime(local).format(context);
    return '$date $time';
  }
}

class _OrderSection extends StatelessWidget {
  final String label;
  final Widget child;

  const _OrderSection({required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      Semantics(
        header: true,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      child,
    ],
  );
}

class _OrderDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _OrderDetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.sm,
    children: [
      Expanded(flex: 2, child: Text(label)),
      Expanded(flex: 3, child: Text(value)),
    ],
  );
}
