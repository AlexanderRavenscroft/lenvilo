import 'package:admin/features/orders/order.dart';
import 'package:admin/features/orders/orders_repository.dart';
import 'package:admin/theme/app_radius.dart';
import 'package:admin/theme/app_spacing.dart';
import 'package:admin/utils/money_formatter.dart';
import 'package:admin/widgets/catalog_thumbnail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderItems extends StatefulWidget {
  final List<OrderItem> items;
  final String currency;

  const OrderItems({super.key, required this.items, required this.currency});

  @override
  State<OrderItems> createState() => _OrderItemsState();
}

class _OrderItemsState extends State<OrderItems> {
  static const _visibleItems = 3;
  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.md,
    AppSpacing.sm,
    AppSpacing.lg,
    AppSpacing.sm,
  );
  final _scroll = ScrollController(keepScrollOffset: false);
  late final _images = context.read<OrdersRepository>().loadItemImages(
    widget.items,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: items.isEmpty
          ? const Padding(padding: _padding, child: Text('No items.'))
          : _buildItems(items),
    );
  }

  Widget _buildItems(List<OrderItem> items) => FutureBuilder<Map<int, String>>(
    future: _images,
    builder: (context, snapshot) {
      final images = snapshot.data ?? const <int, String>{};
      return items.length <= _visibleItems
          ? Padding(
              padding: _padding,
              child: _itemRows(context, items, images: images),
            )
          : _scrollableRows(context, items, images);
    },
  );

  Widget _scrollableRows(
    BuildContext context,
    List<OrderItem> items,
    Map<int, String> images,
  ) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Visibility(
          visible: false,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: SelectionContainer.disabled(
            child: Padding(
              padding: _padding,
              child: _itemRows(context, items.take(_visibleItems)),
            ),
          ),
        ),
        Positioned.fill(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false, overscroll: false),
            child: RawScrollbar(
              controller: _scroll,
              thumbVisibility: true,
              interactive: true,
              thickness: 4,
              radius: const Radius.circular(2),
              mainAxisMargin: AppSpacing.sm,
              crossAxisMargin: AppSpacing.xs,
              thumbColor: colors.onSurfaceVariant.withValues(alpha: 0.45),
              child: SingleChildScrollView(
                controller: _scroll,
                primary: false,
                padding: _padding,
                child: _itemRows(context, items, images: images),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _itemRows(
    BuildContext context,
    Iterable<OrderItem> items, {
    Map<int, String> images = const {},
  }) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        for (final item in items)
          Row(
            spacing: AppSpacing.md,
            children: [
              CatalogThumbnail(url: images[item.productId], size: 52),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: item.name, style: text.titleSmall),
                      TextSpan(
                        text:
                            '\n${item.quantity} × '
                            '${MoneyFormatter.withCurrency(item.unitPriceMinor, widget.currency)} '
                            '· Product #${item.productId}',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
