abstract final class MoneyFormatter {
  static String usd(int amountMinor) => '\$${amount(amountMinor)}';

  static String withCurrency(int amountMinor, String currency) {
    final code = currency.toUpperCase();
    return code == 'USD' ? usd(amountMinor) : '$amountMinor $code minor units';
  }

  static String amount(int amountMinor) {
    final cents = amountMinor.abs();
    final sign = amountMinor < 0 ? '-' : '';
    return '$sign${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
  }
}
