enum ProductSaveFailure {
  permissionDenied('You don’t have permission to save products.'),
  unexpectedResult('Could not confirm the save. Refresh before trying again.'),
  rejected('Could not save the product. Check the values and try again.');

  final String message;

  const ProductSaveFailure(this.message);
}

final class ProductSaveException implements Exception {
  final ProductSaveFailure failure;
  final Object _cause;

  const ProductSaveException(this.failure, this._cause);

  @override
  String toString() => 'Product save failed: $_cause';
}
