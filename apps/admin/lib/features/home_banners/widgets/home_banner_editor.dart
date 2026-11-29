import 'package:admin/features/home_banners/home_banner_draft.dart';
import 'package:admin/widgets/catalog_editor.dart';
import 'package:admin/widgets/catalog_image_field.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show HomeBanner;

class HomeBannerEditor extends StatefulWidget {
  final HomeBanner? banner;
  final bool saving;
  final bool removing;
  final ValueChanged<HomeBannerDraft> onSave;
  final VoidCallback onCancel;
  final VoidCallback? onRemove;

  const HomeBannerEditor({
    super.key,
    required this.banner,
    required this.saving,
    required this.removing,
    required this.onSave,
    required this.onCancel,
    required this.onRemove,
  });

  @override
  State<HomeBannerEditor> createState() => _HomeBannerEditorState();
}

class _HomeBannerEditorState extends State<HomeBannerEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.banner?.title);
  late final _description = TextEditingController(
    text: widget.banner?.description,
  );
  late final _image = TextEditingController(text: widget.banner?.imageUrl);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _image.dispose();
    super.dispose();
  }

  bool get _busy => widget.saving || widget.removing;

  @override
  Widget build(BuildContext context) => CatalogEditor(
    title: widget.banner == null ? 'Add banner' : 'Edit banner',
    formKey: _form,
    saving: widget.saving,
    removing: widget.removing,
    onSave: _submit,
    onCancel: widget.onCancel,
    itemName: widget.banner?.title,
    onRemove: widget.onRemove,
    children: [
      CatalogField.text(
        label: 'Title',
        controller: _title,
        enabled: !_busy,
        validator: (value) => value!.trim().isEmpty ? 'Enter a title.' : null,
      ),
      CatalogField.text(
        label: 'Description',
        controller: _description,
        enabled: !_busy,
        lines: 2,
        validator: (value) =>
            value!.trim().isEmpty ? 'Enter a description.' : null,
      ),
      CatalogImageField(
        framed: true,
        label: 'Image URL',
        controller: _image,
        enabled: !_busy,
        isRequired: true,
        savedUrls: [?widget.banner?.imageUrl.trim()],
        fit: BoxFit.cover,
      ),
    ],
  );

  void _submit() {
    if (!_form.currentState!.validate()) return;
    widget.onSave(
      HomeBannerDraft(
        title: _title.text.trim(),
        description: _description.text.trim(),
        imageUrl: _image.text.trim(),
      ),
    );
  }
}
