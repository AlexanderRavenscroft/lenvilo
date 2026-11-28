String formatProductPrice(int minor) {
  final cents = minor.abs();
  final sign = minor < 0 ? '-' : '';
  return '$sign${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
}
