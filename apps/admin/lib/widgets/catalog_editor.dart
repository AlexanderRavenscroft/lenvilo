import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/catalog_panel.dart';
import 'package:flutter/material.dart';

class CatalogEditor extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final bool saving;
  final bool removing;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final List<Widget> children;
  final Widget? footerNote;
  final String? itemName;
  final String? removeDetails;
  final VoidCallback? onRemove;

  const CatalogEditor({
    super.key,
    required this.title,
    required this.formKey,
    required this.saving,
    this.removing = false,
    required this.onSave,
    required this.onCancel,
    required this.children,
    this.footerNote,
    this.itemName,
    this.removeDetails,
    this.onRemove,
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
                _actions(context),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _actions(BuildContext context) {
    final busy = saving || removing;
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        if (onRemove != null)
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: busy ? null : () => _confirmRemove(context),
            child: Text(removing ? 'Removing…' : 'Remove'),
          ),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton(
                onPressed: busy ? null : onCancel,
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: busy ? null : onSave,
                child: Text(saving ? 'Saving…' : 'Save changes'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        return AlertDialog(
          title: Text('Remove “$itemName”?'),
          content: Text(removeDetails ?? 'This action cannot be undone.'),
          actions: [
            TextButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) onRemove?.call();
  }
}

class CatalogField extends StatelessWidget {
  final String label;
  final Widget child;

  const CatalogField({super.key, required this.label, required this.child});

  factory CatalogField.dropdown({
    required String label,
    required int? value,
    required Map<int, String> options,
    required ValueChanged<int?>? onChanged,
    String? hint,
  }) => CatalogField(
    label: label,
    child: DropdownButtonFormField<int>(
      initialValue: value,
      isExpanded: true,
      decoration: const InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.all(AppSpacing.md),
      ),
      hint: Text(hint ?? 'Select ${label.toLowerCase()}'),
      items: [
        for (final option in options.entries)
          DropdownMenuItem(
            value: option.key,
            child: Text(option.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      validator: (value) =>
          value == null ? 'Choose a ${label.toLowerCase()}.' : null,
      onChanged: onChanged,
    ),
  );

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
