import 'package:admin/features/products/product_price.dart';
import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/catalog_panel.dart';
import 'package:admin/widgets/catalog_thumbnail.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category, Product;

enum _StockFilter {
  all('All stock'),
  inStock('In stock'),
  low('Low stock'),
  out('Out of stock');

  static const lowStockLimit = 5;
  final String label;

  const _StockFilter(this.label);

  bool includes(int quantity) => switch (this) {
    all => true,
    inStock => quantity > 0,
    low => quantity > 0 && quantity <= lowStockLimit,
    out => quantity == 0,
  };
}

class ProductList extends StatefulWidget {
  final List<Product> products;
  final List<Category> categories;
  final int? selectedId;
  final ValueChanged<Product>? onSelect;

  const ProductList({
    super.key,
    required this.products,
    required this.categories,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  int? _categoryId;
  _StockFilter _stock = _StockFilter.all;

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final products = widget.products
        .where(
          (product) =>
              product.name.toLowerCase().contains(query) &&
              (_categoryId == null || product.category.id == _categoryId) &&
              _stock.includes(product.stockQuantity),
        )
        .toList();

    return CatalogPanel(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 550;
          final showCategory = constraints.maxWidth >= 470;
          final scrollControls = constraints.maxHeight < 280;
          final controls = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _filters(compact),
              ),
              _tableRow(showCategory: showCategory),
              const Divider(height: 1),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!scrollControls) controls,
              Expanded(
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false, overscroll: false),
                  child: RawScrollbar(
                    controller: _scroll,
                    thickness: 5,
                    radius: const Radius.circular(3),
                    mainAxisMargin: 6,
                    crossAxisMargin: 4,
                    thumbColor: Theme.of(context).colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.45),
                    child: CustomScrollView(
                      controller: _scroll,
                      primary: false,
                      slivers: [
                        if (scrollControls) SliverToBoxAdapter(child: controls),
                        if (products.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xxl),
                              child: Text(
                                widget.products.isEmpty
                                    ? 'No products yet.'
                                    : 'No products match your filters.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        else
                          SliverList.separated(
                            itemCount: products.length,
                            itemBuilder: (_, index) => _tableRow(
                              product: products[index],
                              showCategory: showCategory,
                            ),
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _filters(bool compact) {
    final search = TextField(
      controller: _search,
      decoration: const InputDecoration(
        hintText: 'Search products',
        prefixIcon: Icon(Icons.search),
        isDense: true,
      ),
      onChanged: (_) => setState(() {}),
    );
    final filters = Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: _filter<int>(_categoryId, {
            null: 'All categories',
            for (final category in widget.categories)
              category.id: category.name,
          }, (id) => setState(() => _categoryId = id)),
        ),
        Expanded(
          child: _filter<_StockFilter>(_stock, {
            for (final filter in _StockFilter.values) filter: filter.label,
          }, (value) => setState(() => _stock = value ?? _StockFilter.all)),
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

  Widget _filter<T>(
    T? value,
    Map<T?, String> options,
    ValueChanged<T?> onChanged,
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
    onChanged: onChanged,
  );

  Widget _tableRow({Product? product, required bool showCategory}) {
    final theme = Theme.of(context);
    final header = product == null
        ? theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)
        : null;
    final selected = product != null && product.id == widget.selectedId;
    final stock = product?.stockQuantity;
    final stockLabel = switch (stock) {
      null => 'Stock',
      0 => 'Out of stock',
      <= _StockFilter.lowStockLimit => '$stock left',
      _ => '$stock',
    };
    final select = widget.onSelect;

    return Material(
      color: selected ? theme.colorScheme.primaryContainer : Colors.transparent,
      child: InkWell(
        onTap: product == null || select == null ? null : () => select(product),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: product == null ? AppSpacing.md : AppSpacing.lg,
          ),
          child: Row(
            children: [
              Expanded(
                flex: showCategory ? 5 : 4,
                child: product == null
                    ? Text('Product', style: header)
                    : Row(
                        spacing: AppSpacing.sm,
                        children: [
                          CatalogThumbnail(
                            url: product.imageUrls.firstOrNull,
                            size: showCategory ? 64 : 40,
                          ),
                          Expanded(
                            child: Text(
                              product.name,
                              style: theme.textTheme.titleSmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
              ),
              if (showCategory)
                Expanded(
                  flex: 3,
                  child: Text(
                    product?.category.name ?? 'Category',
                    style: header,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              Expanded(
                flex: 2,
                child: Text(
                  product == null
                      ? 'Price'
                      : '\$${formatProductPrice(product.priceMinor)}',
                  style: header,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  stockLabel,
                  style: stock == null
                      ? header
                      : TextStyle(
                          color: stock <= _StockFilter.lowStockLimit
                              ? theme.colorScheme.error
                              : null,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
