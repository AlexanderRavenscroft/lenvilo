import 'package:admin/features/products/cubits/products/products_cubit.dart';
import 'package:admin/features/products/cubits/products/products_state.dart';
import 'package:admin/features/products/product_draft.dart';
import 'package:admin/features/products/products_repository.dart';
import 'package:admin/features/products/widgets/product_editor.dart';
import 'package:admin/features/products/widgets/product_list.dart';
import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/admin_snackbar.dart';
import 'package:admin/widgets/catalog_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Product;
import 'package:supabase_flutter/supabase_flutter.dart'
    show PostgrestException, Supabase;

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        ProductsCubit(ProductsRepository(Supabase.instance.client))..load(),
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
    final (catalog, saving) = switch (state) {
      ProductsLoaded(:final catalog) => (catalog, false),
      ProductsSaving(:final catalog) => (catalog, true),
      ProductsInitial() ||
      ProductsLoading() ||
      ProductsLoadFailed() => (null, false),
    };
    if (catalog == null) {
      return Center(
        child: state is ProductsLoadFailed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.md,
                children: [
                  const Text('Could not load products.'),
                  OutlinedButton(
                    onPressed: cubit.load,
                    child: const Text('Try again'),
                  ),
                ],
              )
            : const CircularProgressIndicator(),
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
            onSelect: saving ? null : _select,
          ),
          editor: selected == null && !adding
              ? null
              : ProductEditor(
                  key: ObjectKey(selected),
                  product: selected,
                  categories: catalog.categories,
                  brands: catalog.brands,
                  saving: saving,
                  onSave: (draft) => _save(draft, id: selected?.id),
                  onCancel: () => _select(null),
                ),
          onAdd: saving || adding ? null : () => _select(null, adding: true),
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
    } on PostgrestException catch (error) {
      message = switch (error.code) {
        '42501' => 'Supabase denied the product save (42501).',
        'PGRST116' => 'Supabase did not return a single product (PGRST116).',
        _ => 'Could not save the product. Check the values and try again.',
      };
    } catch (_) {
      message = 'Could not confirm the save. Refresh before trying again.';
    }
    if (mounted) {
      AdminSnackbar.show(context, message, isError: isError);
    }
  }
}
