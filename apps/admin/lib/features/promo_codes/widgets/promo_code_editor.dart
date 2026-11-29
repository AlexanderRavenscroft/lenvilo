import 'package:admin/widgets/catalog_editor.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;

class PromoCodeEditor extends StatefulWidget {
  final Coupon? coupon;
  final Map<int, String> products;
  final bool saving;
  final bool removing;
  final ValueChanged<Coupon> onSave;
  final VoidCallback onCancel;
  final VoidCallback? onRemove;

  const PromoCodeEditor({
    super.key,
    required this.coupon,
    required this.products,
    required this.saving,
    required this.removing,
    required this.onSave,
    required this.onCancel,
    required this.onRemove,
  });

  @override
  State<PromoCodeEditor> createState() => _PromoCodeEditorState();
}

class _PromoCodeEditorState extends State<PromoCodeEditor> {
  final _form = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.coupon?.code);
  late final _discount = TextEditingController(
    text: widget.coupon?.discountPercentage.toString(),
  );
  late int? _productId = widget.coupon?.productId;

  @override
  void dispose() {
    _code.dispose();
    _discount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final busy = widget.saving || widget.removing;
    final products = widget.products;
    return CatalogEditor(
      title: widget.coupon == null ? 'Add promo code' : 'Edit promo code',
      formKey: _form,
      saving: widget.saving,
      removing: widget.removing,
      onSave: _submit,
      onCancel: widget.onCancel,
      itemName: widget.coupon?.code,
      onRemove: widget.onRemove,
      children: [
        CatalogField.text(
          label: 'Code',
          controller: _code,
          enabled: !busy,
          validator: (value) => Coupon.parseCode(value ?? '') == null
              ? 'Use 1–64 letters, digits, hyphens, or underscores.'
              : null,
        ),
        CatalogField.dropdown(
          label: 'Product',
          value: products.containsKey(_productId) ? _productId : null,
          options: products,
          hint: products.isEmpty ? 'No products available' : null,
          onChanged: busy || products.isEmpty ? null : (id) => _productId = id,
        ),
        CatalogField.text(
          label: 'Discount (%)',
          controller: _discount,
          enabled: !busy,
          keyboard: TextInputType.number,
          validator: (value) => _parseDiscount(value ?? '') == null
              ? 'Enter a whole percentage from 1 to 100.'
              : null,
        ),
      ],
    );
  }

  int? _parseDiscount(String value) {
    final percentage = int.tryParse(value.trim(), radix: 10);
    return percentage != null && percentage >= 1 && percentage <= 100
        ? percentage
        : null;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    widget.onSave(
      Coupon(
        code: Coupon.parseCode(_code.text)!,
        productId: _productId!,
        discountPercentage: _parseDiscount(_discount.text)!,
      ),
    );
  }
}
