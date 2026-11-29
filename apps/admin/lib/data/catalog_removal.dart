import 'package:supabase_flutter/supabase_flutter.dart'
    show PostgrestException, SupabaseQueryBuilder;

Future<void> removeCatalogRow(
  SupabaseQueryBuilder table,
  Object key,
  String item, {
  String keyColumn = 'id',
}) async {
  try {
    await table.delete().eq(keyColumn, key).select(keyColumn).single();
  } on PostgrestException catch (error, stackTrace) {
    Error.throwWithStackTrace(CatalogRemoveException(item, error), stackTrace);
  }
}

final class CatalogRemoveException implements Exception {
  static const unexpectedResult =
      'Could not confirm removal. Refresh and try again.';

  final String item;
  final PostgrestException _cause;

  const CatalogRemoveException(this.item, this._cause);

  String get message => switch (_cause.code) {
    '42501' => 'You don’t have permission to remove this $item.',
    '23503' when item == 'brand' || item == 'category' =>
      'Assign its products to another $item before removing this one.',
    '23503' => 'This $item is still in use.',
    'PGRST116' => unexpectedResult,
    _ => 'Could not remove the $item. Try again.',
  };

  @override
  String toString() => 'Could not remove the $item: $_cause';
}
