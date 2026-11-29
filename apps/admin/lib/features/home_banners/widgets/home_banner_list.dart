import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/catalog_list.dart';
import 'package:admin/widgets/catalog_search_list.dart';
import 'package:admin/widgets/catalog_thumbnail.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show HomeBanner;

class HomeBannerList extends StatelessWidget {
  static const _rowInset = AppSpacing.lg;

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
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final descriptionStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final select = onSelect;
    return CatalogSearchList<HomeBanner>(
      items: banners,
      pluralLabel: 'banners',
      nameOf: (banner) => banner.title,
      header: const CatalogListRow(
        isHeader: true,
        horizontalPadding: _rowInset,
        children: [Text('Banner')],
      ),
      itemBuilder: (_, banner) => CatalogListRow(
        horizontalPadding: _rowInset,
        selected: banner.id == selectedId,
        onTap: select == null ? null : () => select(banner),
        children: [
          CatalogThumbnail(
            url: banner.imageUrl,
            size: 80,
            framed: true,
            fit: BoxFit.cover,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm / 2,
              children: [
                Text(
                  banner.title,
                  style: titleStyle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  banner.description,
                  style: descriptionStyle,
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
