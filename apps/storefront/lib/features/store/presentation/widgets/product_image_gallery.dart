import 'package:flutter/material.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class ProductImageGallery extends StatefulWidget {
  final List<String> imageUrls;
  final String productName;

  const ProductImageGallery({
    super.key,
    required this.imageUrls,
    required this.productName,
  });

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: 1.2,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.imageUrls.isEmpty)
            Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                size: AppIconSizes.xLarge,
                color: colors.onSurfaceVariant,
              ),
            ),
          PageView.builder(
            itemCount: widget.imageUrls.length,
            onPageChanged: (index) => setState(() => _selectedIndex = index),
            itemBuilder: (context, index) => _buildImage(
              context,
              widget.imageUrls[index],
              fit: BoxFit.cover,
              label: '${widget.productName}, image ${index + 1}',
            ),
          ),
          if (widget.imageUrls.length > 1)
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        for (
                          var index = 0;
                          index < widget.imageUrls.length;
                          index++
                        )
                          Container(
                            width: AppSpacing.sm,
                            height: AppSpacing.sm,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index == _selectedIndex
                                  ? colors.secondary
                                  : colors.outlineVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImage(
    BuildContext context,
    String url, {
    required BoxFit fit,
    String? label,
  }) {
    return Image.network(
      url,
      fit: fit,
      semanticLabel: label,
      excludeFromSemantics: label == null,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(child: CircularProgressIndicator()),
      errorBuilder: (context, error, stackTrace) => Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: AppIconSizes.xLarge,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
