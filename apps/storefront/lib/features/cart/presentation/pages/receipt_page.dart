import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/cart/domain/checkout_receipt.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class ReceiptPage extends StatelessWidget {
  final CheckoutReceipt receipt;

  const ReceiptPage({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment confirmation')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Gap(AppSpacing.xl),
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.secondary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Icon(
                        Icons.check_rounded,
                        size: AppIconSizes.hero,
                        color: colors.secondary,
                      ),
                    ),
                  ),
                ),
                const Gap(AppSpacing.xl),
                Text(
                  'Your payment was successful',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(AppSpacing.sm),
                Text(
                  'Thank you for shopping with Lenvilo.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const Gap(AppSpacing.xxl),
                _buildDetails(context),
                const Gap(AppSpacing.xl),
                FilledButton(
                  onPressed: () => context.goNamed(AppRoute.store.name),
                  style: FilledButton.styleFrom(
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                  ),
                  child: const Text('Continue shopping'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final address = receipt.shippingAddress;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Order summary',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(AppSpacing.lg),
            for (final item in receipt.items)
              _detailRow(
                context,
                '${item.quantity} × ${item.product.name}',
                _money(item.totalPriceMinor),
              ),
            if (receipt.couponCode case final code?)
              _detailRow(
                context,
                'Coupon (${code.toUpperCase()})',
                '-${_money(receipt.discountMinor)}',
              ),
            _detailRow(
              context,
              'Shipping',
              receipt.shippingMinor == 0
                  ? 'Free'
                  : _money(receipt.shippingMinor),
            ),
            _detailRow(context, 'Tax', _money(receipt.taxMinor)),
            const Gap(AppSpacing.sm),
            Divider(height: 1, color: colors.outlineVariant),
            const Gap(AppSpacing.sm),
            _detailRow(
              context,
              'Total paid',
              _money(receipt.totalMinor),
              emphasized: true,
            ),
            _detailRow(context, 'Date', _formatDate(receipt.paidAt)),
            const Gap(AppSpacing.lg),
            Text(
              'Shipping to',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const Gap(AppSpacing.xs),
            Text(
              address.recipientName,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(AppSpacing.xs),
            Text(
              address.formattedAddress,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    String label,
    String value, {
    bool emphasized = false,
  }) {
    final theme = Theme.of(context);
    final style = emphasized
        ? theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const Gap(AppSpacing.lg),
          Flexible(
            child: Text(value, textAlign: TextAlign.end, style: style),
          ),
        ],
      ),
    );
  }

  String _money(int amountMinor) =>
      '${receipt.currency.toUpperCase()} ${(amountMinor / 100).toStringAsFixed(2)}';

  String _formatDate(DateTime date) {
    String pad(int value) => value.toString().padLeft(2, '0');
    return '${date.year}-${pad(date.month)}-${pad(date.day)} ${pad(date.hour)}:${pad(date.minute)}';
  }
}
