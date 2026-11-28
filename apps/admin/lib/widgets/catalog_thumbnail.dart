import 'package:admin/theme/app_radius.dart';
import 'package:flutter/material.dart';

class CatalogThumbnail extends StatelessWidget {
  final String? url;
  final double size;
  final BoxFit fit;

  const CatalogThumbnail({
    super.key,
    required this.url,
    required this.size,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainer,
      child: Icon(Icons.image_outlined, color: colors.onSurfaceVariant),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: SizedBox.square(
        dimension: size,
        child: imageUrl == null || imageUrl.isEmpty
            ? placeholder
            : Image.network(
                imageUrl,
                fit: fit,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
