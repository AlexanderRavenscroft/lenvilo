import 'package:admin/features/home_banners/home_banners_cubit.dart';
import 'package:admin/features/home_banners/home_banners_repository.dart';
import 'package:admin/features/home_banners/widgets/home_banner_editor.dart';
import 'package:admin/features/home_banners/widgets/home_banner_list.dart';
import 'package:admin/widgets/catalog_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show HomeBanner;

class HomeBannersPage extends StatelessWidget {
  const HomeBannersPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        HomeBannersCubit(context.read<HomeBannersRepository>())..load(),
    child: const _HomeBannersView(),
  );
}

class _HomeBannersView extends StatefulWidget {
  const _HomeBannersView();

  @override
  State<_HomeBannersView> createState() => _HomeBannersViewState();
}

class _HomeBannersViewState extends State<_HomeBannersView> {
  ({HomeBanner? banner, bool adding})? _selection;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<HomeBannersCubit>();
    final state = cubit.state;
    final banners = state.data;
    final saving = state.isSaving;
    final removing = state.isRemoving;
    final busy = saving || removing;
    if (banners == null) {
      return CatalogLoading(
        errorLabel: 'Could not load home banners.',
        onRetry: state.hasLoadFailed ? cubit.load : null,
      );
    }

    return CatalogPage(
      title: 'Home banners',
      addLabel: 'Add banner',
      emptyEditorLabel: 'Select a banner to edit its details.',
      builder: (isWide) {
        final (banner: selected, :adding) =
            _selection ??
            (banner: isWide ? banners.firstOrNull : null, adding: false);
        return (
          list: HomeBannerList(
            banners: banners,
            selectedId: selected?.id,
            onSelect: busy ? null : _select,
          ),
          editor: selected == null && !adding
              ? null
              : HomeBannerEditor(
                  key: ObjectKey(selected),
                  banner: selected,
                  saving: saving,
                  removing: removing,
                  onSave: (draft) => saveCatalogItem(
                    context,
                    save: () => cubit.save(draft, id: selected?.id),
                    onSaved: _select,
                    successMessage: selected == null
                        ? 'Banner added.'
                        : 'Changes saved.',
                  ),
                  onCancel: () => _select(null),
                  onRemove: selected == null
                      ? null
                      : () => removeCatalogItem(
                          context,
                          label: 'Banner',
                          remove: () => cubit.remove(selected.id),
                          onRemoved: () => _select(null),
                        ),
                ),
          onAdd: busy || adding ? null : () => _select(null, adding: true),
        );
      },
    );
  }

  void _select(HomeBanner? banner, {bool adding = false}) {
    setState(() => _selection = (banner: banner, adding: adding));
  }
}
