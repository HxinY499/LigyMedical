import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/color_shift.dart';

/// 指标和注射共用的摘要。异常值和逾期日期单独使用警示色，
/// 其余卡面沿用当前档案色相，控制渐变亮度以保证白字可读。
class SummaryHeader extends StatelessWidget {
  const SummaryHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.detail,
    this.unit = '',
    this.warning = false,
    this.placeholder = false,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String value;
  final String detail;
  final String unit;
  final bool warning;
  final bool placeholder;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = warning ? colors.danger : Colors.white;
    final secondary = warning ? colors.ink : Colors.white;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(19, 18, 19, 18),
      decoration: BoxDecoration(
        color: warning ? colors.dangerSoft : null,
        gradient: warning
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  withRelativeLuminance(
                    colors.primary,
                    colors.isDark ? 0.045 : 0.08,
                  ),
                  withRelativeLuminance(
                    rotateHue(colors.primary, -12),
                    colors.isDark ? 0.10 : 0.16,
                  ),
                ],
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                warning ? FLucideIcons.circleAlert : icon,
                size: 17,
                color: foreground,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: secondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (trailing != null)
                DefaultTextStyle.merge(
                  style: TextStyle(color: secondary),
                  child: trailing!,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: placeholder ? 18 : 34,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                    letterSpacing: -0.5,
                    color: foreground,
                  ),
                ),
              ),
              if (unit.isNotEmpty)
                Text(unit, style: TextStyle(fontSize: 15, color: secondary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(detail, style: TextStyle(fontSize: 13.5, color: secondary)),
        ],
      ),
    );
  }
}
