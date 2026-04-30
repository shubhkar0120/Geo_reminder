// ─────────────────────────────────────────────────────────────────────────────
// repeat_dropdown.dart
// Dropdown for selecting the repeat schedule: Once / Daily / Weekly.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';

class RepeatDropdown extends StatelessWidget {
  const RepeatDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  static const _items = [
    (label: AppStrings.repeatOnce,   value: AppConstants.repeatOnce),
    (label: AppStrings.repeatDaily,  value: AppConstants.repeatDaily),
    (label: AppStrings.repeatWeekly, value: AppConstants.repeatWeekly),
  ];

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Repeat', style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          decoration: const InputDecoration(),
          items: _items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item.value,
                  child: Text(item.label),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}
