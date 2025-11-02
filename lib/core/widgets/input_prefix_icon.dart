import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class InputPrefixIcon extends StatelessWidget {
  const InputPrefixIcon({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final background =
        isDark ? AppColors.borderDark.withValues(alpha: 0.3) : primary.withValues(alpha: 0.08);

    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 8),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, size: 20, color: primary),
      ),
    );
  }
}
