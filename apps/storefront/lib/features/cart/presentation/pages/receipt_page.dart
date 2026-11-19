import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/cart/domain/checkout_receipt.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/formatters/money_formatter.dart';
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
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).paymentConfirmation),
      ),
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
                        AppIcons.check,
                        size: AppIconSizes.hero,
                        color: colors.secondary,
                      ),
                    ),
                  ),
                ),
                const Gap(AppSpacing.xl),
                Text(
                  AppLocalizations.of(context).paymentSuccessful,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(AppSpacing.sm),
                Text(
                  AppLocalizations.of(context).thankYouForShopping,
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
                  child: Text(AppLocalizations.of(context).continueShopping),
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
    String formatAmount(int amountMinor) =>
        MoneyFormatter.withCurrencyCode(amountMinor, receipt.currency);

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
              AppLocalizations.of(context).orderSummary,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(AppSpacing.lg),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                for (final item in receipt.items)
                  _summaryRow(
                    context,
                    label: '${item.quantity} × ${item.product.name}',
                    value: formatAmount(item.totalPriceMinor),
                  ),
                if (receipt.couponCode case final code?)
                  _summaryRow(
                    context,
                    label: AppLocalizations.of(context)
                        .couponWithCode(code.toUpperCase()),
                    value: '-${formatAmount(receipt.discountMinor)}',
                  ),
                _summaryRow(
                  context,
                  label: AppLocalizations.of(context).shipping,
                  value: receipt.shippingMinor == 0
                      ? AppLocalizations.of(context).freeShipping
                      : formatAmount(receipt.shippingMinor),
                ),
                _summaryRow(
                  context,
                  label: AppLocalizations.of(context).tax,
                  value: formatAmount(receipt.taxMinor),
                ),
                Divider(height: 1, color: colors.outlineVariant),
                _summaryRow(
                  context,
                  label: AppLocalizations.of(context).totalPaid,
                  value: formatAmount(receipt.totalMinor),
                  emphasized: true,
                ),
                _summaryRow(
                  context,
                  label: AppLocalizations.of(context).receiptDate,
                  value: _formatDate(receipt.paidAt),
                ),
              ],
            ),
            const Gap(AppSpacing.lg),
            Text(
              AppLocalizations.of(context).shippingTo,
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

  String _formatDate(DateTime date) {
    String pad(int value) => value.toString().padLeft(2, '0');
    return '${date.year}-${pad(date.month)}-${pad(date.day)} ${pad(date.hour)}:${pad(date.minute)}';
  }
}
