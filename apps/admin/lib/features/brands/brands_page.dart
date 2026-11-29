import 'package:admin/features/brands/brands_cubit.dart';
import 'package:admin/features/brands/brands_repository.dart';
import 'package:admin/features/brands/widgets/brand_editor.dart';
import 'package:admin/features/brands/widgets/brand_list.dart';
import 'package:admin/widgets/catalog_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Brand;

class BrandsPage extends StatelessWidget {
  const BrandsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => BrandsCubit(context.read<BrandsRepository>())..load(),
    child: const _BrandsView(),
  );
}

class _BrandsView extends StatefulWidget {
  const _BrandsView();

  @override
  State<_BrandsView> createState() => _BrandsViewState();
}

class _BrandsViewState extends State<_BrandsView> {
  ({Brand? brand, bool adding})? _selection;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BrandsCubit>();
    final state = cubit.state;
    final brands = state.data;
    final saving = state.isSaving;
    final removing = state.isRemoving;
    final busy = saving || removing;
    if (brands == null) {
      return CatalogLoading(
        errorLabel: 'Could not load brands.',
        onRetry: state.hasLoadFailed ? cubit.load : null,
      );
    }

    return CatalogPage(
      title: 'Brands',
      addLabel: 'Add brand',
      emptyEditorLabel: 'Select a brand to edit its details.',
      builder: (isWide) {
        final (brand: selected, :adding) =
            _selection ??
            (brand: isWide ? brands.firstOrNull : null, adding: false);
        return (
          list: BrandList(
            brands: brands,
            selectedId: selected?.id,
            onSelect: busy ? null : _select,
          ),
          editor: selected == null && !adding
              ? null
              : BrandEditor(
                  key: ObjectKey(selected),
                  brand: selected,
                  saving: saving,
                  removing: removing,
                  onSave: (draft) => saveCatalogItem(
                    context,
                    save: () => cubit.save(draft, id: selected?.id),
                    onSaved: _select,
                    successMessage: selected == null
                        ? 'Brand added.'
                        : 'Changes saved.',
                  ),
                  onCancel: () => _select(null),
                  onRemove: selected == null
                      ? null
                      : () => removeCatalogItem(
                          context,
                          label: 'Brand',
                          remove: () => cubit.remove(selected.id),
                          onRemoved: () => _select(null),
                        ),
                ),
          onAdd: busy || adding ? null : () => _select(null, adding: true),
        );
      },
    );
  }

  void _select(Brand? brand, {bool adding = false}) {
    setState(() => _selection = (brand: brand, adding: adding));
  }
}
