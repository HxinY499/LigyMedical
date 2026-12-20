import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// 日期与时间线共用一条轴。让内容决定行高，连线只延伸到组内相邻的记录。
class TimelineRow extends StatelessWidget {
  const TimelineRow({
    super.key,
    required this.day,
    required this.caption,
    required this.first,
    required this.last,
    required this.onTap,
    required this.child,
    this.outlined = false,
  });

  final int day;
  final String caption;
  final bool first;
  final bool last;
  final bool outlined;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const axis = 60.0;
    const center = 27.0;
    return InkWell(
      onTap: onTap,
      child: Stack(
        children: [
          if (!first)
            Positioned(
              left: axis,
              top: 0,
              height: center - 8,
              width: 1,
              child: ColoredBox(color: colors.line),
            ),
          if (!last)
            Positioned(
              left: axis,
              top: center + 8,
              bottom: 0,
              width: 1,
              child: ColoredBox(color: colors.line),
            ),
          Positioned(
            left: axis - 4,
            top: center - 4.5,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: outlined ? colors.surface : colors.primary,
                border: Border.all(color: colors.primary, width: 2),
              ),
            ),
          ),
          if (!first)
            Positioned(
              left: 78,
              right: 16,
              top: 0,
              height: 1,
              child: ColoredBox(color: colors.lineSoft),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 15, 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 38,
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 21,
                            height: 1.15,
                            fontWeight: FontWeight.w600,
                            color: colors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          caption,
                          style: TextStyle(fontSize: 12, color: colors.muted),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 30),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
