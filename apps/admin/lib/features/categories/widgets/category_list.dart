import 'package:admin/widgets/catalog_list.dart';
import 'package:admin/widgets/catalog_search_list.dart';
import 'package:flutter/material.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category;

class CategoryList extends StatelessWidget {
  final List<Category> categories;
  final int? selectedId;
  final ValueChanged<Category>? onSelect;

  const CategoryList({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final select = onSelect;
    return CatalogSearchList<Category>(
      items: categories,
      pluralLabel: 'categories',
      nameOf: (category) => category.name,
      header: CatalogListRow(
        isHeader: true,
        children: [
          Text(
            'Category',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      itemBuilder: (_, category) => CatalogListRow(
        selected: category.id == selectedId,
        onTap: select == null ? null : () => select(category),
        children: [
          Expanded(
            child: Text(
              category.name,
              style: textTheme.titleSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
