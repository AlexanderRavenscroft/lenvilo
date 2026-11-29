import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/catalog_panel.dart';
import 'package:flutter/material.dart';

class CatalogList extends StatefulWidget {
  final Widget controls;
  final Widget header;
  final String emptyLabel;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  const CatalogList({
    super.key,
    required this.controls,
    required this.header,
    required this.emptyLabel,
    required this.itemCount,
    required this.itemBuilder,
  });

  @override
  State<CatalogList> createState() => _CatalogListState();
}

class _CatalogListState extends State<CatalogList> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CatalogPanel(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final scrollControls = constraints.maxHeight < 280;
        final controls = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: widget.controls,
            ),
            widget.header,
            const Divider(height: 1),
          ],
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!scrollControls) controls,
            Expanded(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false, overscroll: false),
                child: RawScrollbar(
                  controller: _scroll,
                  thickness: 5,
                  radius: const Radius.circular(3),
                  mainAxisMargin: 6,
                  crossAxisMargin: 4,
                  thumbColor: Theme.of(context).colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.45),
                  child: CustomScrollView(
                    controller: _scroll,
                    primary: false,
                    slivers: [
                      if (scrollControls) SliverToBoxAdapter(child: controls),
                      if (widget.itemCount == 0)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.xxl),
                            child: Text(
                              widget.emptyLabel,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else
                        SliverList.separated(
                          itemCount: widget.itemCount,
                          itemBuilder: widget.itemBuilder,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class CatalogListRow extends StatelessWidget {
  final bool isHeader;
  final bool selected;
  final double horizontalPadding;
  final double verticalPadding;
  final VoidCallback? onTap;
  final List<Widget> children;

  const CatalogListRow({
    super.key,
    this.isHeader = false,
    this.selected = false,
    this.horizontalPadding = AppSpacing.md,
    this.verticalPadding = AppSpacing.lg,
    this.onTap,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = Row(children: children);
    return Material(
      color: selected ? theme.colorScheme.primaryContainer : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: isHeader ? AppSpacing.md : verticalPadding,
          ),
          child: isHeader
              ? DefaultTextStyle.merge(
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  child: row,
                )
              : row,
        ),
      ),
    );
  }
}

class CatalogSearchField extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String> onChanged;

  const CatalogSearchField({
    super.key,
    required this.hint,
    this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Icons.search),
      isDense: true,
    ),
  );
}
