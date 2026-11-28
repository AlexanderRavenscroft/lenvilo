import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/catalog_panel.dart';
import 'package:flutter/material.dart';

typedef CatalogPageContent = ({
  Widget list,
  Widget? editor,
  VoidCallback? onAdd,
});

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
  final String addLabel;
  final String emptyEditorLabel;
  final CatalogPageContent Function(bool isWide) builder;

  const CatalogPage({
    super.key,
    required this.title,
    required this.addLabel,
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
            spacing: AppSpacing.xl,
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
                  FilledButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add),
                    label: Text(addLabel),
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
