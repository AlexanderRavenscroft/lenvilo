import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/catalog_list.dart';
import 'package:admin/widgets/catalog_search_list.dart';
import 'package:admin/widgets/catalog_thumbnail.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show HomeBanner;

class HomeBannerList extends StatelessWidget {
  final List<HomeBanner> banners;
  final int? selectedId;
  final ValueChanged<HomeBanner>? onSelect;

  const HomeBannerList({
    super.key,
    required this.banners,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final select = onSelect;
    return CatalogSearchList<HomeBanner>(
      items: banners,
      pluralLabel: 'banners',
      nameOf: (banner) => banner.title,
      header: CatalogListRow(
        isHeader: true,
        children: [
          Text(
            'Banner',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      itemBuilder: (_, banner) => CatalogListRow(
        selected: banner.id == selectedId,
        onTap: select == null ? null : () => select(banner),
        children: [
          CatalogThumbnail(url: banner.imageUrl, size: 48, fit: BoxFit.contain),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  banner.title,
                  style: textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  banner.description,
                  style: textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
