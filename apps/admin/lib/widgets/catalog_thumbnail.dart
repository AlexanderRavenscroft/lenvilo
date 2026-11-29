import 'package:admin/theme/app_radius.dart';
import 'package:flutter/material.dart';

class CatalogThumbnail extends StatelessWidget {
  final String? url;
  final double size;
  final BoxFit fit;
  final bool framed;
  final AlignmentGeometry alignment;

  const CatalogThumbnail({
    super.key,
    required this.url,
    required this.size,
    this.fit = BoxFit.cover,
    this.framed = false,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainer,
      child: Icon(Icons.image_outlined, color: colors.onSurfaceVariant),
    );

    final thumbnail = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: SizedBox.square(
        dimension: size,
        child: imageUrl == null || imageUrl.isEmpty
            ? placeholder
            : Image.network(
                imageUrl,
                fit: fit,
                alignment: alignment,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );

    if (!framed) return thumbnail;
    return Material(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: thumbnail,
    );
  }
}
