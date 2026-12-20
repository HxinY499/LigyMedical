import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../core/theme/app_theme.dart';

/// 主操作按钮。空间充足时可在图标旁直接标出操作。
class AppFab extends StatelessWidget {
  const AppFab({
    super.key,
    required this.onPressed,
    this.tooltip,
    this.extended = false,
  });

  final bool extended;

  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = tooltip;
    if (extended &&
        label != null &&
        MediaQuery.sizeOf(context).width >= 320 &&
        MediaQuery.textScalerOf(context).scale(14) <= 18) {
      return SizedBox(
        height: 46,
        child: FloatingActionButton.extended(
          onPressed: onPressed,
          tooltip: label,
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          elevation: 0,
          highlightElevation: 0,
          extendedPadding: const EdgeInsets.symmetric(horizontal: 14),
          extendedIconLabelSpacing: 5,
          shape: const StadiumBorder(),
          icon: const Icon(FLucideIcons.plus, size: 19),
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
        ),
      );
    }
    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip,
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: const CircleBorder(),
      child: const Icon(FLucideIcons.plus, size: 22),
    );
  }
}
