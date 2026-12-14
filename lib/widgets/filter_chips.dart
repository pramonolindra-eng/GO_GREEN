import 'package:flutter/material.dart';

import '../theme.dart';

/// Chip pilihan tunggal (pill) dengan ikon opsional dan state terpilih jelas.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      avatar: icon == null
          ? null
          : Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : AppColors.primary,
            ),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      labelStyle: AppText.body.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: selected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }
}

/// Baris chip yang bisa di-scroll horizontal. [selectedIndex] = -1 → tidak ada.
class FilterChipRow extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.icons,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<IconData>? icons;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: EdgeInsets.only(
                right: i == labels.length - 1 ? 0 : AppSpacing.sm,
              ),
              child: AppChoiceChip(
                label: labels[i],
                icon: icons?[i],
                selected: i == selectedIndex,
                onSelected: () => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }
}
