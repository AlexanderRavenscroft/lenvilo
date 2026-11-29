import 'package:admin/features/orders/order.dart';
import 'package:admin/theme/app_spacing.dart';
import 'package:admin/utils/money_formatter.dart';
import 'package:admin/widgets/catalog_list.dart';
import 'package:flutter/material.dart';

class OrderList extends StatefulWidget {
  final List<Order> orders;
  final int? selectedId;
  final ValueChanged<Order>? onSelect;

  const OrderList({
    super.key,
    required this.orders,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  State<OrderList> createState() => _OrderListState();
}

class _OrderListState extends State<OrderList> {
  final _search = TextEditingController();
  bool _sortByStatus = false;
  int _days = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);
    final select = widget.onSelect;
    final query = _search.text.trim().toLowerCase();
    final now = DateTime.now();
    final cutoff = DateTime(now.year, now.month, now.day - _days + 1);
    final orders = widget.orders.where((order) {
      final searchable =
          '#${order.id} ${order.shippingAddress.recipientName} '
          '${order.stripePaymentIntentId}';
      return searchable.toLowerCase().contains(query) &&
          (_days == 0 || !order.createdAt.isBefore(cutoff));
    }).toList();
    if (_sortByStatus) {
      orders.sort((a, b) {
        final status = a.fulfillmentStatus.index.compareTo(
          b.fulfillmentStatus.index,
        );
        return status == 0 ? b.id.compareTo(a.id) : status;
      });
    }
    return CatalogList(
      controls: LayoutBuilder(
        builder: (_, constraints) => _controls(constraints.maxWidth < 518),
      ),
      itemCount: orders.length,
      emptyLabel: widget.orders.isEmpty
          ? 'No orders yet.'
          : 'No orders match your filters.',
      header: const CatalogListRow(
        isHeader: true,
        children: [
          Expanded(flex: 4, child: Text('Order')),
          Expanded(flex: 3, child: Text('Status')),
          Expanded(flex: 3, child: Text('Total')),
        ],
      ),
      itemBuilder: (_, index) {
        final order = orders[index];
        final recipient = order.shippingAddress.recipientName.trim();
        final reference = '#${order.id}';
        final date = localizations.formatCompactDate(order.createdAt.toLocal());
        return CatalogListRow(
          selected: widget.selectedId == order.id,
          onTap: select == null ? null : () => select(order),
          children: [
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipient.isEmpty ? reference : recipient,
                    style: text.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    recipient.isEmpty ? date : '$reference · $date',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: _StatusChip(status: order.fulfillmentStatus),
            ),
            Expanded(
              flex: 3,
              child: Text(
                MoneyFormatter.withCurrency(order.totalMinor, order.currency),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _controls(bool compact) {
    final search = CatalogSearchField(
      controller: _search,
      hint: 'Search orders',
      onChanged: (_) => setState(() {}),
    );
    final filters = Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: _dropdown(_sortByStatus, const {
            false: 'Newest first',
            true: 'By status',
          }, (value) => setState(() => _sortByStatus = value)),
        ),
        Expanded(
          child: _dropdown(_days, const {
            0: 'All dates',
            7: 'Last 7 days',
            30: 'Last 30 days',
            90: 'Last 90 days',
          }, (value) => setState(() => _days = value)),
        ),
      ],
    );
    return compact
        ? Column(spacing: AppSpacing.sm, children: [search, filters])
        : Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(child: search),
              Expanded(child: filters),
            ],
          );
  }

  Widget _dropdown<T extends Object>(
    T value,
    Map<T, String> options,
    ValueChanged<T> onChanged,
  ) => DropdownButtonFormField<T>(
    initialValue: value,
    isExpanded: true,
    decoration: const InputDecoration(
      isDense: true,
      contentPadding: EdgeInsets.all(AppSpacing.md),
    ),
    items: [
      for (final option in options.entries)
        DropdownMenuItem(
          value: option.key,
          child: Text(option.value, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
  );
}

class _StatusChip extends StatelessWidget {
  final FulfillmentStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (background, foreground) = switch (status) {
      FulfillmentStatus.newOrder => (
        colors.surfaceContainer,
        colors.onSurfaceVariant,
      ),
      FulfillmentStatus.processing => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      FulfillmentStatus.completed => (
        const Color(0xFFE1F1E5),
        const Color(0xFF285637),
      ),
    };
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: background,
          shape: const StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            status.label,
            style: theme.textTheme.labelSmall?.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}
