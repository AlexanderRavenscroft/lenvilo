import 'dart:async';

import 'package:admin/data/catalog_queries.dart';
import 'package:admin/data/catalog_save_exception.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;
import 'package:supabase_flutter/supabase_flutter.dart';

typedef PromoCodesCatalog = ({List<Coupon> coupons, Map<int, String> products});

final class PromoCodesRepository {
  static const _columns = 'code, product_id, discount_percentage';
  final SupabaseClient _client;

  PromoCodesRepository(this._client);

  Future<PromoCodesCatalog> load() async {
    final (coupons, productRows) = await (
      _loadCoupons(),
      loadCatalogRowsById(_client.from('products'), 'id, name'),
    ).wait;
    productRows.sort((a, b) {
      final byName = (a['name'] as String).toLowerCase().compareTo(
        (b['name'] as String).toLowerCase(),
      );
      return byName == 0 ? (a['id'] as int).compareTo(b['id'] as int) : byName;
    });
    return (
      coupons: coupons,
      products: Map<int, String>.unmodifiable({
        for (final row in productRows)
          (row['id'] as int): row['name'] as String,
      }),
    );
  }

  Future<Coupon> save(Coupon coupon, {String? previousCode}) async {
    final table = _client.from('coupons');
    final values = {
      'code': coupon.code,
      'product_id': coupon.productId,
      'discount_percentage': coupon.discountPercentage,
    };
    try {
      final write = previousCode == null
          ? table.insert(values)
          : table.update(values).eq('code', previousCode);
      return Coupon.fromJson(await write.select(_columns).single());
    } on PostgrestException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        CatalogSaveException('promo code', error),
        stackTrace,
      );
    }
  }

  Future<void> remove(String code) => removeCatalogRow(
    _client.from('coupons'),
    code,
    'promo code',
    keyColumn: 'code',
  );

  Future<List<Coupon>> _loadCoupons() async {
    const pageSize = 100;
    final coupons = <Coupon>[];
    String? afterCode;
    while (true) {
      var query = _client.from('coupons').select(_columns);
      if (afterCode != null) query = query.gt('code', afterCode);
      final rows = await query.order('code', ascending: true).limit(pageSize);
      if (rows.isEmpty) return List<Coupon>.unmodifiable(coupons);
      coupons.addAll(rows.map(Coupon.fromJson));
      afterCode = coupons.last.code;
    }
  }
}
