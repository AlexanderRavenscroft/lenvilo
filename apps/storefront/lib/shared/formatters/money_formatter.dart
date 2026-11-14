abstract final class MoneyFormatter {
  static String usd(int amountMinor) => '\$${_amount(amountMinor)}';

  static String withCurrencyCode(int amountMinor, String currencyCode) =>
      '${currencyCode.toUpperCase()} ${_amount(amountMinor)}';

  static String _amount(int amountMinor) =>
      (amountMinor / 100).toStringAsFixed(2);
}
