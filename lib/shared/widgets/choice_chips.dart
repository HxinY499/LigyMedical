import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// 一组可点的小胶囊。选中态走品牌色浅底 + 品牌色字。
class ChoiceChips extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.labels,
    required this.onTap,
    this.selected,
  });

  final List<String> labels;
  final ValueChanged<String> onTap;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final label in labels)
          AppChip(
            label: label,
            selected: label == selected,
            onTap: () => onTap(label),
          ),
      ],
    );
  }
}

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = selected ? colors.primaryInk : colors.muted;
    return Material(
      color: selected ? colors.primarySoft : colors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? colors.primarySoft : colors.lineSoft,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          highlightColor: colors.pressed,
          splashColor: colors.ripple,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: foreground),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
