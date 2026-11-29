import 'package:admin/data/catalog_removal.dart';
import 'package:admin/data/catalog_saving.dart' show CatalogSaveException;
import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/admin_snackbar.dart';
import 'package:admin/widgets/catalog_panel.dart';
import 'package:flutter/material.dart';

typedef CatalogPageContent = ({
  Widget list,
  Widget? editor,
  VoidCallback? onAdd,
});

Future<void> saveCatalogItem<T extends Object>(
  BuildContext context, {
  required Future<T?> Function() save,
  required ValueChanged<T> onSaved,
  required String successMessage,
}) async {
  String? errorMessage;
  try {
    final saved = await save();
    if (!context.mounted || saved == null) return;
    onSaved(saved);
  } on CatalogSaveException catch (error) {
    errorMessage = error.message;
  } catch (_) {
    errorMessage = CatalogSaveException.unexpectedResult;
  }
  if (context.mounted) {
    AdminSnackbar.show(
      context,
      errorMessage ?? successMessage,
      isError: errorMessage != null,
    );
  }
}

Future<void> removeCatalogItem(
  BuildContext context, {
  required String label,
  required Future<bool> Function() remove,
  required VoidCallback onRemoved,
}) async {
  try {
    if (!await remove() || !context.mounted) return;
    onRemoved();
    AdminSnackbar.show(context, '$label removed.');
  } on CatalogRemoveException catch (error) {
    if (context.mounted) {
      AdminSnackbar.show(context, error.message, isError: true);
    }
  } catch (_) {
    if (context.mounted) {
      AdminSnackbar.show(
        context,
        CatalogRemoveException.unexpectedResult,
        isError: true,
      );
    }
  }
}

class CatalogLoading extends StatelessWidget {
  final String errorLabel;
  final VoidCallback? onRetry;

  const CatalogLoading({super.key, required this.errorLabel, this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: onRetry == null
        ? const CircularProgressIndicator()
        : Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.md,
            children: [
              Text(errorLabel),
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ),
  );
}

class CatalogPage extends StatelessWidget {
  final String title;
  final String? addLabel;
  final String emptyEditorLabel;
  final CatalogPageContent Function(bool isWide) builder;

  const CatalogPage({
    super.key,
    required this.title,
    this.addLabel,
    required this.emptyEditorLabel,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 960;
        final (:list, :editor, :onAdd) = builder(isWide);
        final scrollableEditor = editor == null
            ? null
            : SingleChildScrollView(
                key: ValueKey(editor.key),
                primary: false,
                child: editor,
              );

        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xl - AppSpacing.xs,
            children: [
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (addLabel case final label?)
                    FilledButton.icon(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add),
                      label: Text(label),
                    ),
                ],
              ),
              Expanded(
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.lg,
                        children: [
                          Expanded(flex: 7, child: list),
                          Expanded(
                            flex: 6,
                            child:
                                scrollableEditor ??
                                Align(
                                  alignment: Alignment.topLeft,
                                  child: CatalogPanel(
                                    child: Padding(
                                      padding: const EdgeInsets.all(
                                        AppSpacing.xl,
                                      ),
                                      child: Text(emptyEditorLabel),
                                    ),
                                  ),
                                ),
                          ),
                        ],
                      )
                    : IndexedStack(
                        index: scrollableEditor == null ? 0 : 1,
                        sizing: StackFit.expand,
                        children: [
                          list,
                          scrollableEditor ?? const SizedBox.shrink(),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
