abstract final class MoneyFormatter {
  static String usd(int amountMinor) => '\$${amount(amountMinor)}';

  static String amount(int amountMinor) {
    final cents = amountMinor.abs();
    final sign = amountMinor < 0 ? '-' : '';
    return '$sign${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
  }
}
