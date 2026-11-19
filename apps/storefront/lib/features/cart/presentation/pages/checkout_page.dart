import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/cart/data/stripe_payment_repository.dart';
import 'package:storefront/features/cart/domain/cart_exception.dart';
import 'package:storefront/features/cart/domain/cart_repository.dart';
import 'package:storefront/features/cart/domain/checkout_totals.dart';
import 'package:storefront/features/cart/domain/payment_exception.dart';
import 'package:storefront/features/cart/domain/payment_repository.dart';
import 'package:storefront/features/cart/presentation/cart_failure_message_mapper.dart';
import 'package:storefront/features/cart/presentation/cubits/cart/cart_cubit.dart';
import 'package:storefront/features/cart/presentation/cubits/checkout/checkout_cubit.dart';
import 'package:storefront/features/cart/presentation/payment_failure_message_mapper.dart';
import 'package:storefront/features/cart/presentation/widgets/checkout_item_tile.dart';
import 'package:storefront/features/cart/presentation/widgets/shipping_address_section.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/formatters/money_formatter.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) => RepositoryProvider<PaymentRepository>(
    create: (_) => StripePaymentRepository(theme: () => Theme.of(context)),
    child: BlocProvider(
      create: (context) => CheckoutCubit(
        paymentRepository: context.read<PaymentRepository>(),
        cartRepository: context.read<CartRepository>(),
      ),
      child: const _CheckoutView(),
    ),
  );
}

class _CheckoutView extends StatefulWidget {
  const _CheckoutView();

  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  final _couponController = TextEditingController();
  bool _isShowingLoading = false;

  @override
  void dispose() {
    _couponController.dispose();
    _dismissLoading();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<CheckoutCubit, CheckoutState>(
    listener: _onCheckoutChanged,
    builder: (context, checkout) => PopScope(
      canPop: !checkout.isBusy,
      child: BlocBuilder<CartCubit, CartState>(
        builder: (context, cart) => Scaffold(
          appBar: AppBar(title: Text(AppLocalizations.of(context).orderReview)),
          body: SafeArea(
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: cart.isEmpty
                  ? [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildEmpty(context),
                      ),
                    ]
                  : _buildSlivers(context, cart, checkout),
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _buildSlivers(
    BuildContext context,
    CartState cart,
    CheckoutState checkout,
  ) => [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      sliver: SliverList.separated(
        itemCount: cart.items.length,
        separatorBuilder: (context, index) => const Gap(AppSpacing.md),
        itemBuilder: (context, index) {
          final item = cart.items[index];
          return CheckoutItemTile(key: ValueKey(item.product.id), item: item);
        },
      ),
    ),
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PromoCodeField(
              enabled: !checkout.isBusy,
              controller: _couponController,
              isApplying: checkout is CheckoutApplyingCoupon,
              onApply: () {
                FocusScope.of(context).unfocus();
                context.read<CheckoutCubit>().applyCoupon(
                  _couponController.text,
                  cart.items,
                );
              },
            ),
            if (checkout.coupon case final coupon?)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).appliedCoupon(
                        coupon.code.toUpperCase(),
                        coupon.discountPercentage,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: checkout.isBusy
                        ? null
                        : () {
                            _couponController.clear();
                            context.read<CheckoutCubit>().removeCoupon();
                          },
                    child: Text(AppLocalizations.of(context).remove),
                  ),
                ],
              ),
            const Gap(AppSpacing.xl),
            _OrderReviewDetails(
              totals: CheckoutTotals.fromItems(
                cart.items,
                coupon: checkout.coupon,
              ),
              onPay:
                  !checkout.isBusy &&
                      (cart is CartLoaded || cart is CartFailure)
                  ? () {
                      FocusScope.of(context).unfocus();
                      context.read<CheckoutCubit>().pay(cart.items);
                    }
                  : null,
              onAddressChanged: context.read<CheckoutCubit>().selectAddress,
            ),
          ],
        ),
      ),
    ),
  ];

  Future<void> _onCheckoutChanged(
    BuildContext context,
    CheckoutState checkout,
  ) async {
    if (checkout is CheckoutPreparingPayment) {
      _showLoading(AppLocalizations.of(context).preparingPayment);
      return;
    }
    if (checkout is! CheckoutSuccess) {
      await _dismissLoading();
      if (!context.mounted) return;
      if (checkout is CheckoutFailure) {
        AppSnackBar.showSnackBar(
          context,
          _failureMessage(AppLocalizations.of(context), checkout.code),
          type: SnackBarType.error,
        );
      }
      return;
    }
    final receipt = checkout.receipt;
    _showLoading(AppLocalizations.of(context).finishingCheckout);
    final cleared = await context.read<CartCubit>().removePurchasedItems(
      receipt.items,
    );
    await _dismissLoading();
    if (!context.mounted) return;
    if (!cleared) {
      AppSnackBar.showSnackBar(
        context,
        AppLocalizations.of(context).paidCartNotCleared,
        duration: const Duration(seconds: 8),
      );
    }
    context.goNamed(AppRoute.receipt.name, extra: receipt);
  }

  String _failureMessage(AppLocalizations l10n, Enum code) => switch (code) {
    final CartExceptionCode cartCode => CartFailureMessageMapper.forCoupon(
      l10n,
      cartCode,
    ),
    final PaymentExceptionCode paymentCode =>
      PaymentFailureMessageMapper.forPayment(l10n, paymentCode),
    final CheckoutFailureCode checkoutCode => switch (checkoutCode) {
      CheckoutFailureCode.invalidCoupon => l10n.invalidCouponCode,
      CheckoutFailureCode.couponProductMissing => l10n.couponProductMissing,
      CheckoutFailureCode.couponProductRemoved => l10n.couponProductRemoved,
      CheckoutFailureCode.missingShippingAddress => l10n.missingShippingAddress,
      CheckoutFailureCode.unexpectedPaymentFailure =>
        l10n.paymentCompletionFailed,
    },
    _ => l10n.checkoutUnknownError,
  };

  void _showLoading(String status) {
    _isShowingLoading = true;
    EasyLoading.show(status: status, maskType: EasyLoadingMaskType.black);
  }

  Future<void> _dismissLoading() async {
    if (!_isShowingLoading) return;
    _isShowingLoading = false;
    await EasyLoading.dismiss(animation: false);
  }

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.cart,
              size: AppIconSizes.hero,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const Gap(AppSpacing.lg),
            Text(
              AppLocalizations.of(context).cartEmpty,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(AppSpacing.sm),
            Text(
              AppLocalizations.of(context).cartEmptyDescription,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpacing.xl),
            FilledButton(
              onPressed: () => context.goNamed(AppRoute.store.name),
              child: Text(AppLocalizations.of(context).browseProducts),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoCodeField extends StatelessWidget {
  final bool enabled;
  final TextEditingController controller;
  final VoidCallback onApply;
  final bool isApplying;

  const _PromoCodeField({
    required this.enabled,
    required this.controller,
    required this.onApply,
    required this.isApplying,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    return TextField(
      controller: controller,
      onSubmitted: (_) {
        if (enabled) onApply();
      },
      enabled: enabled,
      textCapitalization: TextCapitalization.characters,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context).promoCodeHint,
        filled: false,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: FilledButton.tonal(
            onPressed: enabled ? onApply : null,
            style: FilledButton.styleFrom(
              backgroundColor: colors.surfaceContainer,
              foregroundColor: colors.onSurface,
              minimumSize: const Size(72, 48),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            ),
            child: Text(
              isApplying
                  ? AppLocalizations.of(context).checkingCoupon
                  : AppLocalizations.of(context).applyCoupon,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderReviewDetails extends StatelessWidget {
  final CheckoutTotals totals;
  final VoidCallback? onPay;
  final ValueChanged<UserAddress?> onAddressChanged;

  const _OrderReviewDetails({
    required this.totals,
    required this.onPay,
    required this.onAddressChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(color: colors.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _summaryRow(
                  context,
                  label: AppLocalizations.of(context).subtotal,
                  value: MoneyFormatter.usd(totals.subtotalMinor),
                ),
                if (totals.discountMinor > 0) ...[
                  const Gap(AppSpacing.sm),
                  _summaryRow(
                    context,
                    label: AppLocalizations.of(context).couponDiscount,
                    value: '-${MoneyFormatter.usd(totals.discountMinor)}',
                  ),
                ],
                const Gap(AppSpacing.sm),
                _summaryRow(
                  context,
                  label: AppLocalizations.of(context).shipping,
                  value: totals.shippingMinor == 0
                      ? AppLocalizations.of(context).freeShipping
                      : MoneyFormatter.usd(totals.shippingMinor),
                ),
                const Gap(AppSpacing.sm),
                _summaryRow(
                  context,
                  label: AppLocalizations.of(context)
                      .taxWithRate(CheckoutTotals.taxPercentage),
                  value: MoneyFormatter.usd(totals.taxMinor),
                ),
                const Gap(AppSpacing.lg),
                _summaryRow(
                  context,
                  label: AppLocalizations.of(context).orderTotal,
                  value: MoneyFormatter.usd(totals.totalMinor),
                  emphasized: true,
                ),
                const Gap(AppSpacing.xl),
                Divider(height: 1, color: colors.outlineVariant),
                const Gap(AppSpacing.lg),
                ShippingAddressSection(onChanged: onAddressChanged),
              ],
            ),
          ),
        ),
        const Gap(AppSpacing.xl),
        FilledButton(
          onPressed: onPay,
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              const Icon(AppIcons.payment, size: AppIconSizes.small),
              Text(
                AppLocalizations.of(context).payWithCard,
                textAlign: TextAlign.center,
              ),
              Text(MoneyFormatter.usd(totals.totalMinor)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(
    BuildContext context, {
    required String label,
    required String value,
    bool emphasized = false,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final style = emphasized
        ? textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : textTheme.bodyMedium;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: style)),
        const Gap(AppSpacing.lg),
        Expanded(
          child: Text(value, textAlign: TextAlign.end, style: style),
        ),
      ],
    );
  }
}
