import 'package:admin/widgets/catalog_editor.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category;

class CategoryEditor extends StatefulWidget {
  final Category? category;
  final bool saving;
	final bool removing;
  final ValueChanged<String> onSave;
  final VoidCallback onCancel;
	final VoidCallback? onRemove;

  const CategoryEditor({
    super.key,
    required this.category,
    required this.saving,
		required this.removing,
    required this.onSave,
    required this.onCancel,
		required this.onRemove,
  });

  @override
  State<CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<CategoryEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CatalogEditor(
    title: widget.category == null ? 'Add category' : 'Edit category',
    formKey: _form,
		saving: widget.saving,
		removing: widget.removing,
    onSave: _submit,
    onCancel: widget.onCancel,
		itemName: widget.category?.name,
		onRemove: widget.onRemove,
		children: [
			CatalogField.name(controller: _name, enabled: !widget.saving && !widget.removing),
		],
  );

  void _submit() {
    if (!_form.currentState!.validate()) return;
    widget.onSave(_name.text.trim());
  }
}
