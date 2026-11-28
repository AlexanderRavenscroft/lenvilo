import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/catalog_list.dart';
import 'package:admin/widgets/catalog_search_list.dart';
import 'package:admin/widgets/catalog_thumbnail.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Brand;

class BrandList extends StatelessWidget {
  final List<Brand> brands;
  final int? selectedId;
  final ValueChanged<Brand>? onSelect;

  const BrandList({
    super.key,
    required this.brands,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final header = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final select = onSelect;

    return CatalogSearchList<Brand>(
      items: brands,
      pluralLabel: 'brands',
      nameOf: (brand) => brand.name,
      header: CatalogListRow(
        isHeader: true,
        children: [
          Expanded(flex: 5, child: Text('Brand', style: header)),
          Expanded(flex: 2, child: Text('Status', style: header)),
        ],
      ),
      itemBuilder: (_, brand) => CatalogListRow(
        selected: brand.id == selectedId,
        onTap: select == null ? null : () => select(brand),
        children: [
          Expanded(
            flex: 5,
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                CatalogThumbnail(
                  url: brand.logoUrl,
                  size: 40,
                  fit: BoxFit.contain,
                ),
                Expanded(
                  child: Text(
                    brand.name,
                    style: theme.textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(brand.isVerified ? 'Verified' : 'Unverified'),
          ),
        ],
      ),
    );
  }
}
