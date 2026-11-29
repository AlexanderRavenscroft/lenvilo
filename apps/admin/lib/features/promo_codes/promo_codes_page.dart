import 'package:admin/data/catalog_save_exception.dart';
import 'package:admin/features/promo_codes/cubits/promo_code/promo_codes_cubit.dart';
import 'package:admin/features/promo_codes/cubits/promo_code/promo_codes_state.dart';
import 'package:admin/features/promo_codes/promo_codes_repository.dart';
import 'package:admin/features/promo_codes/widgets/promo_code_editor.dart';
import 'package:admin/features/promo_codes/widgets/promo_code_list.dart';
import 'package:admin/widgets/admin_snackbar.dart';
import 'package:admin/widgets/catalog_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;

class PromoCodesPage extends StatelessWidget {
  const PromoCodesPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        PromoCodesCubit(context.read<PromoCodesRepository>())..load(),
    child: const _PromoCodesView(),
  );
}

class _PromoCodesView extends StatefulWidget {
  const _PromoCodesView();

  @override
  State<_PromoCodesView> createState() => _PromoCodesViewState();
}

class _PromoCodesViewState extends State<_PromoCodesView> {
  ({Coupon? coupon, bool adding})? _selection;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PromoCodesCubit>();
    final state = cubit.state;
    final (catalog, saving, removing) = switch (state) {
      PromoCodesLoaded(:final catalog) => (catalog, false, false),
      PromoCodesSaving(:final catalog) => (catalog, true, false),
      PromoCodesRemoving(:final catalog) => (catalog, false, true),
      PromoCodesInitial() ||
      PromoCodesLoading() ||
      PromoCodesLoadFailed() => (null, false, false),
    };
    if (catalog == null) {
      return CatalogLoading(
        errorLabel: 'Could not load promo codes.',
        onRetry: state is PromoCodesLoadFailed ? cubit.load : null,
      );
    }
    final busy = saving || removing;
    return CatalogPage(
      title: 'Promo codes',
      addLabel: 'Add promo code',
      emptyEditorLabel: 'Select a promo code to edit its details.',
      builder: (isWide) {
        final (coupon: selected, :adding) =
            _selection ??
            (
              coupon: isWide ? catalog.coupons.firstOrNull : null,
              adding: false,
            );
        return (
          list: PromoCodeList(
            coupons: catalog.coupons,
            products: catalog.products,
            selectedCode: selected?.code,
            onSelect: busy ? null : _select,
          ),
          editor: selected == null && !adding
              ? null
              : PromoCodeEditor(
                  key: ObjectKey(selected),
                  coupon: selected,
                  products: catalog.products,
                  saving: saving,
                  removing: removing,
                  onSave: (coupon) =>
                      _save(coupon, previousCode: selected?.code),
                  onCancel: () => _select(null),
                  onRemove: selected == null
                      ? null
                      : () => removeCatalogItem(
                          context,
                          label: 'Promo code',
                          remove: () => cubit.remove(selected.code),
                          onRemoved: () => _select(null),
                        ),
                ),
          onAdd: busy || adding ? null : () => _select(null, adding: true),
        );
      },
    );
  }

  void _select(Coupon? coupon, {bool adding = false}) {
    setState(() => _selection = (coupon: coupon, adding: adding));
  }

  Future<void> _save(Coupon coupon, {required String? previousCode}) async {
    final cubit = context.read<PromoCodesCubit>();
    String message;
    var isError = true;
    try {
      final saved = await cubit.save(coupon, previousCode: previousCode);
      if (!mounted || saved == null) return;
      _select(saved);
      message = previousCode == null ? 'Promo code added.' : 'Changes saved.';
      isError = false;
    } on CatalogSaveException catch (error) {
      message = error.message;
    } catch (_) {
      message = CatalogSaveException.unexpectedResult;
    }
    if (mounted) AdminSnackbar.show(context, message, isError: isError);
  }
}
