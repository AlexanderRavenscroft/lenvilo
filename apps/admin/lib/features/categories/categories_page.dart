import 'package:admin/data/catalog_saving.dart' show CatalogSaveException;
import 'package:admin/features/categories/categories_repository.dart';
import 'package:admin/features/categories/cubits/categories_cubit.dart';
import 'package:admin/features/categories/cubits/categories_state.dart';
import 'package:admin/features/categories/widgets/category_editor.dart';
import 'package:admin/features/categories/widgets/category_list.dart';
import 'package:admin/widgets/admin_snackbar.dart';
import 'package:admin/widgets/catalog_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category;

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        CategoriesCubit(context.read<CategoriesRepository>())..load(),
    child: const _CategoriesView(),
  );
}

class _CategoriesView extends StatefulWidget {
  const _CategoriesView();

  @override
  State<_CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<_CategoriesView> {
  ({Category? category, bool adding})? _selection;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CategoriesCubit>();
    final state = cubit.state;
    final (categories, saving, removing) = switch (state) {
      CategoriesLoaded(:final categories) => (categories, false, false),
      CategoriesSaving(:final categories) => (categories, true, false),
      CategoriesRemoving(:final categories) => (categories, false, true),
      CategoriesInitial() ||
      CategoriesLoading() ||
      CategoriesLoadFailed() => (null, false, false),
    };
    final busy = saving || removing;
    if (categories == null) {
      return CatalogLoading(
        errorLabel: 'Could not load categories.',
        onRetry: state is CategoriesLoadFailed ? cubit.load : null,
      );
    }

    return CatalogPage(
      title: 'Categories',
      addLabel: 'Add category',
      emptyEditorLabel: 'Select a category to edit its details.',
      builder: (isWide) {
        final (category: selected, :adding) =
            _selection ??
            (category: isWide ? categories.firstOrNull : null, adding: false);
        return (
          list: CategoryList(
            categories: categories,
            selectedId: selected?.id,
            onSelect: busy ? null : _select,
          ),
          editor: selected == null && !adding
              ? null
              : CategoryEditor(
                  key: ObjectKey(selected),
                  category: selected,
                  saving: saving,
                  removing: removing,
                  onSave: (name) => _save(name, id: selected?.id),
                  onCancel: () => _select(null),
                  onRemove: selected == null
                      ? null
                      : () => removeCatalogItem(
                          context,
                          label: 'Category',
                          remove: () => cubit.remove(selected.id),
                          onRemoved: () => _select(null),
                        ),
                ),
          onAdd: busy || adding ? null : () => _select(null, adding: true),
        );
      },
    );
  }

  void _select(Category? category, {bool adding = false}) {
    setState(() => _selection = (category: category, adding: adding));
  }

  Future<void> _save(String name, {required int? id}) async {
    final cubit = context.read<CategoriesCubit>();
    String message;
    var isError = true;
    try {
      final saved = await cubit.save(name, id: id);
      if (!mounted || saved == null) return;
      _select(saved);
      message = id == null ? 'Category added.' : 'Changes saved.';
      isError = false;
    } on CatalogSaveException catch (error) {
      message = error.message;
    } catch (_) {
      message = CatalogSaveException.unexpectedResult;
    }
    if (mounted) AdminSnackbar.show(context, message, isError: isError);
  }
}
