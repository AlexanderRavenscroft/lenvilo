import 'dart:async';

import 'package:admin/data/catalog_removal.dart';
import 'package:admin/data/catalog_saving.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;
import 'package:supabase_flutter/supabase_flutter.dart';

typedef PromoCodesCatalog = ({List<Coupon> coupons, Map<int, String> products});

final class PromoCodesRepository {
  static const _columns = 'code, product_id, discount_percentage';
  final SupabaseClient _client;

  PromoCodesRepository(this._client);

  Future<PromoCodesCatalog> load() async {
    final (couponRows, productRows) = await (
      _client.from('coupons').select(_columns),
      _client.from('products').select('id, name'),
    ).wait;
    return (
      coupons: List<Coupon>.unmodifiable(couponRows.map(Coupon.fromJson)),
      products: Map<int, String>.unmodifiable({
        for (final row in productRows)
          (row['id'] as int): row['name'] as String,
      }),
    );
  }

  Future<Coupon> save(Coupon coupon, {String? previousCode}) {
    final table = _client.from('coupons');
    final values = {
      'code': coupon.code,
      'product_id': coupon.productId,
      'discount_percentage': coupon.discountPercentage,
    };
    return saveCatalogRow('promo code', () async {
      final write = previousCode == null
          ? table.insert(values)
          : table.update(values).eq('code', previousCode);
      return Coupon.fromJson(await write.select(_columns).single());
    });
  }

  Future<void> remove(String code) => removeCatalogRow(
    _client.from('coupons'),
    code,
    'promo code',
    keyColumn: 'code',
  );
}
