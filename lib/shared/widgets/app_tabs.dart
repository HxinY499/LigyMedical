import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_motion.dart';
import '../../core/theme/app_theme.dart';

/// 等宽滑动分段控件。带图标时使用主题色滑块，适合就诊、体检等类型切换。
class AppTabs<T> extends StatelessWidget {
  const AppTabs({
    super.key,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onChanged,
    this.iconOf,
  });

  final List<T> values;
  final String Function(T value) labelOf;
  final T selected;
  final ValueChanged<T> onChanged;
  final IconData Function(T value)? iconOf;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = context.motion(const Duration(milliseconds: 180));
    final radius = iconOf == null ? context.radii.block : context.radii.card;
    final index = math.max(0, values.indexOf(selected));
    return Container(
      height: iconOf == null
          ? 40
          : math.max(50, MediaQuery.textScalerOf(context).scale(16) + 22),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: iconOf == null ? colors.fill : colors.surface,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth = constraints.maxWidth / values.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: duration,
                curve: Curves.easeOutCubic,
                left: slotWidth * index,
                top: 0,
                bottom: 0,
                width: slotWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: iconOf == null ? colors.surface : colors.primarySoft,
                    borderRadius: BorderRadius.circular(
                      math.max(0, radius - 4),
                    ),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final value in values)
                    Expanded(child: _tab(context, value, duration)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _tab(BuildContext context, T value, Duration duration) {
    final colors = context.colors;
    final active = value == selected;
    final icon = iconOf?.call(value);
    final foreground = icon == null ? colors.primary : colors.primaryInk;
    final color = active ? foreground : colors.muted;
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(value),
        child: AnimatedDefaultTextStyle(
          duration: duration,
          style: DefaultTextStyle.of(context).style.copyWith(
            fontSize: icon == null ? 13.5 : 15,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: color,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(labelOf(value))),
            ],
          ),
        ),
      ),
    );
  }
}
