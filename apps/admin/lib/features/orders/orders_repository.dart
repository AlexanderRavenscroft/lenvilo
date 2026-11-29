import 'package:admin/data/catalog_saving.dart';
import 'package:admin/features/orders/order.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class OrdersRepository {
  static const _columns =
      'id, user_id, stripe_payment_intent_id, items, shipping_address, '
      'subtotal_minor, coupon_code, discount_minor, shipping_minor, tax_minor, '
      'total_minor, currency, created_at, paid_at, fulfillment_status';
  final SupabaseClient _client;

  OrdersRepository(this._client);

  Future<List<Order>> load() async {
    final rows = await _client
        .from('orders')
        .select(_columns)
        .not('paid_at', 'is', null)
        .order('id', ascending: false);
    return List<Order>.unmodifiable(rows.map(Order.fromJson));
  }

  Future<Map<int, String>> loadItemImages(List<OrderItem> items) async {
    if (items.isEmpty) return const <int, String>{};
    final ids = items.map((item) => item.productId).toSet().toList();
    final rows = await _client
        .from('products')
        .select('id, image_urls')
        .inFilter('id', ids);
    final images = <int, String>{};
    for (final row in rows) {
      final urls = row['image_urls'] as List?;
      final image = urls?.whereType<String>().firstOrNull;
      if (image != null) images[row['id'] as int] = image;
    }
    return images;
  }

  Future<Order> updateFulfillmentStatus(
    Order order,
    FulfillmentStatus status,
  ) => saveCatalogRow('order', () async {
    final row = await _client
        .from('orders')
        .update({'fulfillment_status': status.value})
        .eq('id', order.id)
        .eq('fulfillment_status', order.fulfillmentStatus.value)
        .not('paid_at', 'is', null)
        .select(_columns)
        .single();
    return Order.fromJson(row);
  });
}
