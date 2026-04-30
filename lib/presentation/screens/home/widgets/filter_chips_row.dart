// ─────────────────────────────────────────────────────────────────────────────
// filter_chips_row.dart
// Horizontally scrollable FilterChip row: All / Active / Triggered.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';

/// Emits the selected filter string when a chip is tapped.
class FilterChipsRow extends StatelessWidget {
  const FilterChipsRow({
    super.key,
    required this.activeFilter,
    required this.onFilterChanged,
  });

  final String activeFilter;
  final ValueChanged<String> onFilterChanged;

  static const _chips = [
    (label: AppStrings.filterAll,       value: AppConstants.filterAll),
    (label: AppStrings.filterActive,    value: AppConstants.filterActive),
    (label: AppStrings.filterTriggered, value: AppConstants.filterTriggered),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final chip     = _chips[i];
          final selected = activeFilter == chip.value;
          return FilterChip(
            label:    Text(chip.label),
            selected: selected,
            onSelected: (_) => onFilterChanged(chip.value),
            showCheckmark: false,
            avatar: selected
                ? const Icon(Icons.check_rounded, size: 16)
                : null,
          );
        },
      ),
    );
  }
}
