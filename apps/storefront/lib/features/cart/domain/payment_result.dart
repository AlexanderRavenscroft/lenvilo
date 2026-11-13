class PaymentResult {
  final String id;
  final int amountMinor;
  final String currency;

  const PaymentResult({
    required this.id,
    required this.amountMinor,
    required this.currency,
  });
}
