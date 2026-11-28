import 'package:admin/features/brands/brand_draft.dart';
import 'package:admin/widgets/catalog_editor.dart';
import 'package:admin/widgets/catalog_image_field.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Brand;

class BrandEditor extends StatefulWidget {
  final Brand? brand;
  final bool saving;
  final ValueChanged<BrandDraft> onSave;
  final VoidCallback onCancel;

  const BrandEditor({
    super.key,
    required this.brand,
    required this.saving,
    required this.onSave,
    required this.onCancel,
  });

  @override
  State<BrandEditor> createState() => _BrandEditorState();
}

class _BrandEditorState extends State<BrandEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.brand?.name);
  late final _logo = TextEditingController(text: widget.brand?.logoUrl);
  late bool _verified = widget.brand?.isVerified ?? false;

  @override
  void dispose() {
    _name.dispose();
    _logo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CatalogEditor(
    title: widget.brand == null ? 'Add brand' : 'Edit brand',
    formKey: _form,
    saving: widget.saving,
    onSave: _submit,
    onCancel: widget.onCancel,
    children: [
      CatalogField.name(controller: _name, enabled: !widget.saving),
      CatalogImageField(
        label: 'Logo URL (optional)',
        controller: _logo,
        enabled: !widget.saving,
        savedUrls: [
          if (widget.brand?.logoUrl case final String url) url.trim(),
        ],
        fit: BoxFit.contain,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Verified'),
        value: _verified,
        onChanged: widget.saving
            ? null
            : (value) => setState(() => _verified = value),
      ),
    ],
  );

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final savedUrl = widget.brand?.logoUrl;
    final url = _logo.text == savedUrl ? savedUrl : _logo.text.trim();
    widget.onSave(
      BrandDraft(
        name: _name.text.trim(),
        logoUrl: url == null || url.isEmpty ? null : url,
        isVerified: _verified,
      ),
    );
  }
}
