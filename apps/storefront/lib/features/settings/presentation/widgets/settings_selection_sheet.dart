import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class SettingsSelectionSheet<T> extends StatelessWidget {
  final String title;
  final T selectedValue;
  final List<T> values;
  final String Function(T) labelBuilder;
  final IconData Function(T)? iconBuilder;

  const SettingsSelectionSheet({
    super.key,
    required this.title,
    required this.selectedValue,
    required this.values,
    required this.labelBuilder,
    this.iconBuilder,
  });

  static Future<V?> show<V>(
    BuildContext context, {
    required String title,
    required V selectedValue,
    required List<V> values,
    required String Function(V) labelBuilder,
    IconData Function(V)? iconBuilder,
  }) => showModalBottomSheet<V>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (context) => SettingsSelectionSheet<V>(
      title: title,
      selectedValue: selectedValue,
      values: values,
      labelBuilder: labelBuilder,
      iconBuilder: iconBuilder,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconBuilder = this.iconBuilder;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(AppSpacing.md),
              Flexible(
                child: RadioGroup<T>(
                  groupValue: selectedValue,
                  onChanged: (value) {
                    if (value != null) Navigator.of(context).pop(value);
                  },
                  child: ListView.separated(
                    shrinkWrap: true,
                    primary: false,
                    padding: EdgeInsets.zero,
                    itemCount: values.length,
                    separatorBuilder: (context, index) =>
                        const Gap(AppSpacing.xs),
                    itemBuilder: (context, index) {
                      final value = values[index];
                      final isSelected = value == selectedValue;
                      return RadioListTile<T>(
                        value: value,
                        title: Text(labelBuilder(value)),
                        secondary: iconBuilder == null
                            ? null
                            : Icon(
                                iconBuilder(value),
                                fill: isSelected ? 1 : 0,
                              ),
                        selected: isSelected,
                        selectedTileColor: theme.colorScheme.surfaceContainer,
                        controlAffinity: ListTileControlAffinity.trailing,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
