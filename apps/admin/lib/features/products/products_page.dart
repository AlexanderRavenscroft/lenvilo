import 'package:admin/data/catalog_save_exception.dart';
import 'package:admin/features/products/cubits/products/products_cubit.dart';
import 'package:admin/features/products/cubits/products/products_state.dart';
import 'package:admin/features/products/product_draft.dart';
import 'package:admin/features/products/products_repository.dart';
import 'package:admin/features/products/widgets/product_editor.dart';
import 'package:admin/features/products/widgets/product_list.dart';
import 'package:admin/widgets/admin_snackbar.dart';
import 'package:admin/widgets/catalog_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Product;

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        ProductsCubit(context.read<ProductsRepository>())..load(),
    child: const _ProductsView(),
  );
}

class _ProductsView extends StatefulWidget {
  const _ProductsView();

  @override
  State<_ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<_ProductsView> {
  ({Product? product, bool adding})? _selection;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ProductsCubit>();
    final state = cubit.state;
    final (catalog, saving, removing) = switch (state) {
      ProductsLoaded(:final catalog) => (catalog, false, false),
      ProductsSaving(:final catalog) => (catalog, true, false),
      ProductsRemoving(:final catalog) => (catalog, false, true),
      ProductsInitial() ||
      ProductsLoading() ||
      ProductsLoadFailed() => (null, false, false),
    };
    final busy = saving || removing;
    if (catalog == null) {
      return CatalogLoading(
        errorLabel: 'Could not load products.',
        onRetry: state is ProductsLoadFailed ? cubit.load : null,
      );
    }

    return CatalogPage(
      title: 'Products',
      addLabel: 'Add product',
      emptyEditorLabel: 'Select a product to edit its details.',
      builder: (isWide) {
        final (product: selected, :adding) =
            _selection ??
            (
              product: isWide ? catalog.products.firstOrNull : null,
              adding: false,
            );
        return (
          list: ProductList(
            products: catalog.products,
            categories: catalog.categories,
            selectedId: selected?.id,
            onSelect: busy ? null : _select,
          ),
          editor: selected == null && !adding
              ? null
              : ProductEditor(
                  key: ObjectKey(selected),
                  product: selected,
                  categories: catalog.categories,
                  brands: catalog.brands,
                  saving: saving,
                  removing: removing,
                  onSave: (draft) => _save(draft, id: selected?.id),
                  onCancel: () => _select(null),
                  onRemove: selected == null
                      ? null
                      : () => removeCatalogItem(
                          context,
                          label: 'Product',
                          remove: () => cubit.remove(selected.id),
                          onRemoved: () => _select(null),
                        ),
                ),
          onAdd: busy || adding ? null : () => _select(null, adding: true),
        );
      },
    );
  }

  void _select(Product? product, {bool adding = false}) {
    setState(() => _selection = (product: product, adding: adding));
  }

  Future<void> _save(ProductDraft draft, {required int? id}) async {
    final cubit = context.read<ProductsCubit>();
    String message;
    var isError = true;
    try {
      final saved = await cubit.save(draft, id: id);
      if (!mounted || saved == null) return;
      _select(saved);
      message = id == null ? 'Product added.' : 'Changes saved.';
      isError = false;
    } on CatalogSaveException catch (error) {
      message = error.message;
    } catch (_) {
      message = CatalogSaveException.unexpectedResult;
    }
    if (mounted) {
      AdminSnackbar.show(context, message, isError: isError);
    }
  }
}
