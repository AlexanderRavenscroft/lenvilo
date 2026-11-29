import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/catalog_editor.dart';
import 'package:admin/widgets/catalog_thumbnail.dart';
import 'package:flutter/material.dart';

class CatalogImageField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final Iterable<String> savedUrls;
  final bool isRequired;
  final BoxFit fit;
  final bool framed;

  const CatalogImageField({
    super.key,
    required this.label,
    required this.controller,
    required this.enabled,
    this.savedUrls = const [],
    this.isRequired = false,
    this.fit = BoxFit.cover,
    this.framed = false,
  });

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.md,
    children: [
      ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) {
          final url = value.text.trim();
          return CatalogThumbnail(
            url: _isImageUrl(url) ? url : null,
            size: 64,
            framed: framed,
            fit: fit,
          );
        },
      ),
      Expanded(
        child: CatalogField.text(
          label: label,
          controller: controller,
          enabled: enabled,
          keyboard: TextInputType.url,
          hint: 'https://…',
          validator: (value) {
            final url = value!.trim();
            if (url.isEmpty) return isRequired ? 'Enter an image URL.' : null;
            if (_isImageUrl(url) || savedUrls.contains(url)) {
              return null;
            }
            return 'Enter an HTTP or HTTPS URL.';
          },
        ),
      ),
    ],
  );

  bool _isImageUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }
}
