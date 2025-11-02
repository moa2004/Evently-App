import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../localization/app_localizations.dart';
import '../models/event_category.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onSelected,
  });

  final EventCategory category;
  final bool isSelected;
  final ValueChanged<EventCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final label = category.localizedTitle(localization);

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(category),
      labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isSelected ? Colors.white : AppColors.textSecondaryLight,
            fontWeight: FontWeight.w600,
          ),
      backgroundColor: Theme.of(context).cardColor,
      selectedColor: AppColors.primaryBlue,
      side: BorderSide(
        color: isSelected ? Colors.transparent : AppColors.borderLight,
        width: 1,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    );
  }
}
