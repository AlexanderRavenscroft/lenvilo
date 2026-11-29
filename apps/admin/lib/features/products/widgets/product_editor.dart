import 'package:admin/features/products/product_draft.dart';
import 'package:admin/theme/app_spacing.dart';
import 'package:admin/utils/money_formatter.dart';
import 'package:admin/widgets/catalog_editor.dart';
import 'package:admin/widgets/catalog_image_field.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart'
    show Brand, Category, Product;

class ProductEditor extends StatefulWidget {
  final Product? product;
  final List<Category> categories;
  final List<Brand> brands;
  final bool saving;
  final bool removing;
  final ValueChanged<ProductDraft> onSave;
  final VoidCallback onCancel;
  final VoidCallback? onRemove;

  const ProductEditor({
    super.key,
    required this.product,
    required this.categories,
    required this.brands,
    required this.saving,
    required this.removing,
    required this.onSave,
    required this.onCancel,
    required this.onRemove,
  });

  @override
  State<ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<ProductEditor> {
  static const _imageSlots = 3;
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late final _price = TextEditingController(
    text: _priceText(widget.product?.priceMinor),
  );
  late final _originalPrice = TextEditingController(
    text: _priceText(widget.product?.originalPriceMinor),
  );
  late final _stock = TextEditingController(
    text: widget.product?.stockQuantity.toString() ?? '0',
  );
  late final _images = List.generate(_imageSlots, (index) {
    final urls = widget.product?.imageUrls ?? const <String>[];
    return TextEditingController(text: index < urls.length ? urls[index] : '');
  });
  late int? _categoryId = widget.product?.category.id;
  late int? _brandId = widget.product?.brand.id;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _price,
      _originalPrice,
      _stock,
      ..._images,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _busy => widget.saving || widget.removing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final product = widget.product;
    final extraImages = product?.imageUrls.skip(_imageSlots).length ?? 0;
    final categories = {
      for (final category in widget.categories) category.id: category.name,
    };
    final brands = {for (final brand in widget.brands) brand.id: brand.name};
    if (product != null) {
      categories.putIfAbsent(product.category.id, () => product.category.name);
      brands.putIfAbsent(product.brand.id, () => product.brand.name);
    }

    return CatalogEditor(
      title: product == null ? 'Add product' : 'Edit product',
      formKey: _form,
      saving: widget.saving,
      removing: widget.removing,
      onSave: _submit,
      onCancel: widget.onCancel,
      itemName: product?.name,
      onRemove: widget.onRemove,
      removeDetails: 'Removing this product clears it from carts and wishlists and deletes its coupons.',
      footerNote: extraImages > 0
          ? Text(
              'Additional saved images: $extraImages',
              style: textTheme.bodySmall,
            )
          : null,
      children: [
        CatalogField.name(controller: _name, enabled: !_busy),
        _field('Description', _description, lines: 2),
        _pair(
          _dropdown(
            'Category',
            _categoryId,
            categories,
            (value) => _categoryId = value,
          ),
          _dropdown('Brand', _brandId, brands, (value) => _brandId = value),
        ),
        _pair(
          _priceField('Price (USD)', _price),
          _priceField('Original price (USD)', _originalPrice, optional: true),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: _field(
              'Stock quantity',
              _stock,
              keyboard: TextInputType.number,
              validator: (value) {
                final quantity = int.tryParse(value!.trim());
                return quantity == null || quantity < 0 || quantity > 2147483647
                    ? 'Enter a valid stock quantity.'
                    : null;
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Text(
            'Product images',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        for (final (index, controller) in _images.indexed)
          CatalogImageField(
            label: 'Image URL ${index + 1}',
            controller: controller,
            enabled: !_busy,
            savedUrls: product?.imageUrls ?? const [],
          ),
      ],
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    int lines = 1,
    TextInputType? keyboard,
    FormFieldValidator<String>? validator,
  }) => CatalogField.text(
    label: label,
    controller: controller,
    enabled: !_busy,
    lines: lines,
    keyboard: keyboard,
    validator: validator,
  );

  Widget _priceField(
    String label,
    TextEditingController controller, {
    bool optional = false,
  }) => _field(
    label,
    controller,
    keyboard: const TextInputType.numberWithOptions(decimal: true),
    validator: (value) {
      final text = value!.trim();
      return (optional && text.isEmpty) || _minorUnits(text) != null
          ? null
          : 'Enter a valid USD amount.';
    },
  );

  Widget _dropdown(
    String label,
    int? current,
    Map<int, String> options,
    ValueChanged<int?> onChanged,
  ) {
    return CatalogField(
      label: label,
      child: DropdownButtonFormField<int>(
        initialValue: current,
        isExpanded: true,
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.all(AppSpacing.md),
        ),
        hint: Text('Select ${label.toLowerCase()}'),
        items: [
          for (final option in options.entries)
            DropdownMenuItem(
              value: option.key,
              child: Text(option.value, overflow: TextOverflow.ellipsis),
            ),
        ],
        validator: (value) =>
            value == null ? 'Choose a ${label.toLowerCase()}.' : null,
        onChanged: _busy ? null : onChanged,
      ),
    );
  }

  Widget _pair(Widget first, Widget second) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth < 370
        ? Column(spacing: AppSpacing.md, children: [first, second])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.lg,
            children: [
              Expanded(child: first),
              Expanded(child: second),
            ],
          ),
  );

  String? _priceText(int? value) =>
      value == null ? null : MoneyFormatter.amount(value);

  int? _minorUnits(String value) {
    final match = RegExp(r'^([0-9]{1,8})(?:\.([0-9]{1,2}))?$')
        .firstMatch(value);
    if (match == null) return null;
    final units =
        int.parse(match[1]!) * 100 +
        int.parse((match[2] ?? '').padRight(2, '0'));
    return units <= 2147483647 ? units : null;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    widget.onSave(
      ProductDraft(
        name: _name.text.trim(),
        description: _description.text.trim(),
        categoryId: _categoryId!,
        brandId: _brandId!,
        priceMinor: _minorUnits(_price.text.trim())!,
        originalPriceMinor: _minorUnits(_originalPrice.text.trim()),
        stockQuantity: int.parse(_stock.text.trim()),
        imageUrls: [
          for (final image in _images)
            if (image.text.trim().isNotEmpty) image.text.trim(),
          ...?widget.product?.imageUrls.skip(_imageSlots),
        ],
      ),
    );
  }
}
