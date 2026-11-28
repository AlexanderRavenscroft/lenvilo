import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/catalog_panel.dart';
import 'package:flutter/material.dart';

class CatalogEditor extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final List<Widget> children;
  final Widget? footerNote;

  const CatalogEditor({
    super.key,
    required this.title,
    required this.formKey,
    required this.saving,
    required this.onSave,
    required this.onCancel,
    required this.children,
    this.footerNote,
  });

  @override
  Widget build(BuildContext context) => CatalogPanel(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            ...children,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?footerNote,
                const Divider(height: AppSpacing.xl),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton(
                      onPressed: saving ? null : onCancel,
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: saving ? null : onSave,
                      child: Text(saving ? 'Saving…' : 'Save changes'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class CatalogField extends StatelessWidget {
  final String label;
  final Widget child;

  const CatalogField({super.key, required this.label, required this.child});

  factory CatalogField.name({
    required TextEditingController controller,
    required bool enabled,
  }) => CatalogField.text(
    label: 'Name',
    controller: controller,
    enabled: enabled,
    validator: (value) => value!.trim().isEmpty ? 'Enter a name.' : null,
  );

  factory CatalogField.text({
    required String label,
    required TextEditingController controller,
    required bool enabled,
    int lines = 1,
    TextInputType? keyboard,
    String? hint,
    FormFieldValidator<String>? validator,
  }) => CatalogField(
    label: label,
    child: TextFormField(
      controller: controller,
      enabled: enabled,
      maxLines: lines,
      keyboardType: keyboard,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        contentPadding: const EdgeInsets.all(AppSpacing.md),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm / 2,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      child,
    ],
  );
}
