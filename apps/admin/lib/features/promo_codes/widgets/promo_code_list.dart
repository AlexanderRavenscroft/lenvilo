import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/catalog_list.dart';
import 'package:admin/widgets/catalog_search_list.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;

class PromoCodeList extends StatelessWidget {
  final List<Coupon> coupons;
  final Map<int, String> products;
  final String? selectedCode;
  final ValueChanged<Coupon>? onSelect;

  const PromoCodeList({
    super.key,
    required this.coupons,
    required this.products,
    required this.selectedCode,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final select = onSelect;
    return CatalogSearchList<Coupon>(
      items: coupons,
      pluralLabel: 'promo codes',
      nameOf: (coupon) => coupon.code,
      header: const CatalogListRow(
        isHeader: true,
        children: [
          Expanded(flex: 3, child: Text('Code')),
          Expanded(flex: 9, child: Text('Product')),
          Expanded(flex: 3, child: Text('Discount')),
        ],
      ),
      itemBuilder: (_, coupon) => CatalogListRow(
        verticalPadding: AppSpacing.lg + AppSpacing.sm / 2,
        selected: coupon.code == selectedCode,
        onTap: select == null ? null : () => select(coupon),
        children: [
          Expanded(
            flex: 3,
            child: Text(
              coupon.code,
              style: theme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 9,
            child: Text(
              products[coupon.productId] ?? 'Product #${coupon.productId}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(flex: 3, child: Text('${coupon.discountPercentage}%')),
        ],
      ),
    );
  }
}
