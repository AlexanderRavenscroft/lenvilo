import 'package:admin/data/catalog_save_exception.dart';
import 'package:admin/features/home_banners/cubits/home_banner/home_banners_cubit.dart';
import 'package:admin/features/home_banners/cubits/home_banner/home_banners_state.dart';
import 'package:admin/features/home_banners/home_banner_draft.dart';
import 'package:admin/features/home_banners/home_banners_repository.dart';
import 'package:admin/features/home_banners/widgets/home_banner_editor.dart';
import 'package:admin/features/home_banners/widgets/home_banner_list.dart';
import 'package:admin/widgets/admin_snackbar.dart';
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
    final (banners, saving, removing) = switch (state) {
      HomeBannersLoaded(:final banners) => (banners, false, false),
      HomeBannersSaving(:final banners) => (banners, true, false),
      HomeBannersRemoving(:final banners) => (banners, false, true),
      HomeBannersInitial() ||
      HomeBannersLoading() ||
      HomeBannersLoadFailed() => (null, false, false),
    };
    final busy = saving || removing;
    if (banners == null) {
      return CatalogLoading(
        errorLabel: 'Could not load home banners.',
        onRetry: state is HomeBannersLoadFailed ? cubit.load : null,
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
                  onSave: (draft) => _save(draft, id: selected?.id),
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

  Future<void> _save(HomeBannerDraft draft, {required int? id}) async {
    final cubit = context.read<HomeBannersCubit>();
    String message;
    var isError = true;
    try {
      final saved = await cubit.save(draft, id: id);
      if (!mounted || saved == null) return;
      _select(saved);
      message = id == null ? 'Banner added.' : 'Changes saved.';
      isError = false;
    } on CatalogSaveException catch (error) {
      message = error.message;
    } catch (_) {
      message = CatalogSaveException.unexpectedResult;
    }
    if (mounted) AdminSnackbar.show(context, message, isError: isError);
  }
}
