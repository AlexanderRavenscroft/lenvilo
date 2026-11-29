import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

Future<T> saveCatalogRow<T>(String item, Future<T> Function() write) async {
  try {
    return await write();
  } on PostgrestException catch (error, stackTrace) {
    Error.throwWithStackTrace(CatalogSaveException(item, error), stackTrace);
  }
}

final class CatalogSaveException implements Exception {
  static const unexpectedResult =
      'Could not confirm the save. Refresh before trying again.';

  final String item;
  final PostgrestException _cause;

  const CatalogSaveException(this.item, this._cause);

  String get message => switch (_cause.code) {
    '42501' => 'You don’t have permission to save this $item.',
    '23505' => 'This $item already exists.',
    'PGRST116' => unexpectedResult,
    _ => 'Could not save the $item. Check the values and try again.',
  };

  @override
  String toString() => 'Could not save the $item: $_cause';
}
