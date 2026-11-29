import 'package:supabase_flutter/supabase_flutter.dart';

Future<List<Map<String, dynamic>>> loadCatalogRowsById(
  SupabaseQueryBuilder table,
  String columns,
) async {
  const pageSize = 100;
  final rows = <Map<String, dynamic>>[];
  int? beforeId;

  late List<Map<String, dynamic>> page;
  do {
    var query = table.select(columns);
    if (beforeId != null) query = query.lt('id', beforeId);
    page = await query.order('id', ascending: false).limit(pageSize);
    rows.addAll(page);
    if (page.isNotEmpty) beforeId = page.last['id'] as int;
  } while (page.isNotEmpty);
  return rows;
}
