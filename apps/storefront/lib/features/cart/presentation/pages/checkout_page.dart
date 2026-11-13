import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/cart/data/stripe_payment_repository.dart';
import 'package:storefront/features/cart/domain/payment_repository.dart';
import 'package:storefront/features/cart/presentation/cubits/cart/cart_cubit.dart';
import 'package:storefront/features/cart/presentation/cubits/checkout/checkout_cubit.dart';
import 'package:storefront/features/cart/presentation/widgets/checkout_item_tile.dart';
import 'package:storefront/features/cart/presentation/widgets/shipping_address_section.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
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
      create: (context) =>
          CheckoutCubit(paymentRepository: context.read<PaymentRepository>()),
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
  bool _isShowingLoading = false;

  @override
  void dispose() {
    _dismissLoading();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<CheckoutCubit, CheckoutState>(
        listener: _onCheckoutChanged,
        builder: (context, checkout) => PopScope(
          canPop: !checkout.isBusy,
          child: BlocBuilder<CartCubit, CartState>(
            builder: (context, cart) => Scaffold(
              appBar: AppBar(title: const Text('Order review')),
              body: SafeArea(
                child: CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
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
            _PromoCodeField(enabled: !checkout.isBusy),
            const Gap(AppSpacing.xl),
            _OrderReviewDetails(
              totalPrice:
                  '\$${(cart.totalPriceMinor / 100).toStringAsFixed(2)}',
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
      _showLoading('Preparing payment...');
      return;
    }
    if (checkout is! CheckoutSuccess) {
      await _dismissLoading();
      if (!context.mounted) return;
      if (checkout is CheckoutFailure) {
        AppSnackBar.showSnackBar(
          context,
          checkout.message,
          type: SnackBarType.error,
          replacePrevious: true,
        );
      }
      return;
    }
    final receipt = checkout.receipt;
    _showLoading('Finishing checkout...');
    final cleared = await context.read<CartCubit>().removePurchasedItems(
      receipt.items,
    );
    await _dismissLoading();
    if (!context.mounted) return;
    if (!cleared) {
      AppSnackBar.showSnackBar(
        context,
        'Payment succeeded, but your cart could not be cleared. Remove the purchased items before paying again.',
        durationSec: 8,
        replacePrevious: true,
      );
    }
    context.goNamed(AppRoute.receipt.name, extra: receipt);
  }

  void _showLoading(String status) {
    _isShowingLoading = true;
    EasyLoading.show(status: status, maskType: EasyLoadingMaskType.black);
  }

  Future<void> _dismissLoading() async {
    if (!_isShowingLoading) return;
    _isShowingLoading = false;
    await EasyLoading.dismiss(animation: false);
  }

  Widget _buildEmpty(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: AppIconSizes.hero,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const Gap(AppSpacing.lg),
          Text(
            'Your bag is empty',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Gap(AppSpacing.sm),
          const Text(
            'Add products to your bag to get started.',
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpacing.xl),
          FilledButton(
            onPressed: () => context.goNamed(AppRoute.store.name),
            child: const Text('Browse products'),
          ),
        ],
      ),
    ),
  );
}

class _PromoCodeField extends StatelessWidget {
  final bool enabled;

  const _PromoCodeField({required this.enabled});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    return TextField(
      enabled: enabled,
      textCapitalization: TextCapitalization.characters,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Have a promo code? Enter here',
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: FilledButton.tonal(
            onPressed: enabled
                ? () => AppSnackBar.showSnackBar(
                    context,
                    'Promo codes are not available yet.',
                    replacePrevious: true,
                  )
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: colors.surfaceContainer,
              foregroundColor: colors.onSurface,
              minimumSize: const Size(72, 48),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: const Text('Apply'),
          ),
        ),
      ),
    );
  }
}

class _OrderReviewDetails extends StatelessWidget {
  final String totalPrice;
  final VoidCallback? onPay;
  final ValueChanged<UserAddress?> onAddressChanged;

  const _OrderReviewDetails({
    required this.totalPrice,
    required this.onPay,
    required this.onAddressChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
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
            _OrderSummaryRow(label: 'Subtotal', value: totalPrice),
            const Gap(AppSpacing.sm),
            const _OrderSummaryRow(label: 'Shipping fee', value: '\$0.00'),
            const Gap(AppSpacing.sm),
            const _OrderSummaryRow(label: 'Tax fee', value: '\$0.00'),
            const Gap(AppSpacing.lg),
            _OrderSummaryRow(
              label: 'Order total',
              value: totalPrice,
              emphasized: true,
            ),
            const Gap(AppSpacing.xl),
            Divider(height: 1, color: colors.outlineVariant),
            const Gap(AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Payment method',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Gap(AppSpacing.sm),
                TextButton(
                  onPressed: onPay,
                  child: const Text(
                    'Pay',
                    semanticsLabel: 'Choose a payment method and pay',
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.sm),
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Icon(
                      Icons.credit_card_rounded,
                      size: AppIconSizes.medium,
                      color: colors.primary,
                    ),
                  ),
                ),
                const Gap(AppSpacing.md),
                Expanded(
                  child: Text(
                    'Select a payment method',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.xl),
            ShippingAddressSection(onChanged: onAddressChanged),
          ],
        ),
      ),
    );
  }
}

class _OrderSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasized;

  const _OrderSummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = emphasized
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyMedium;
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
