import 'package:admin/widgets/catalog_list.dart';
import 'package:flutter/material.dart';

class CatalogSearchList<T> extends StatefulWidget {
  final List<T> items;
  final String pluralLabel;
  final String Function(T) nameOf;
  final Widget header;
  final Widget Function(BuildContext, T) itemBuilder;

  const CatalogSearchList({
    super.key,
    required this.items,
    required this.pluralLabel,
    required this.nameOf,
    required this.header,
    required this.itemBuilder,
  });

  @override
  State<CatalogSearchList<T>> createState() => _CatalogSearchListState<T>();
}

class _CatalogSearchListState<T> extends State<CatalogSearchList<T>> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final items = widget.items
        .where((item) => widget.nameOf(item).toLowerCase().contains(query))
        .toList();
    final label = widget.pluralLabel;

    return CatalogList(
      controls: CatalogSearchField(
        hint: 'Search $label',
        controller: _search,
        onChanged: (_) => setState(() {}),
      ),
      header: widget.header,
      emptyLabel: widget.items.isEmpty
          ? 'No $label yet.'
          : 'No $label match your search.',
      itemCount: items.length,
      itemBuilder: (context, index) =>
          widget.itemBuilder(context, items[index]),
    );
  }
}
