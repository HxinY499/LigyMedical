import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../application/indicator_range.dart';
import 'indicator_chart.dart';
import 'indicator_screen.dart';
import '../../profiles/presentation/profile_theme.dart';

/// 档案里所有填过数值的指标，最近测过的在前。
class IndicatorsTab extends ConsumerWidget {
  const IndicatorsTab({super.key, required this.profileId});

  final String profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final series = ref.watch(indicatorSeriesProvider(profileId));
    return series.when(
      loading: () => const SliverToBoxAdapter(),
      error: (error, _) => SliverToBoxAdapter(
        child: EmptyState(
          icon: FLucideIcons.circleAlert,
          title: '读取失败',
          detail: '$error',
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const SliverToBoxAdapter(
            child: EmptyState(icon: FLucideIcons.chartLine, title: '还没有指标'),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _SeriesRow(
              series: items[index],
              onTap: () => Navigator.of(context).push(
                profileRoute<void>(
                  profileId,
                  (_) => IndicatorScreen(
                    profileId: profileId,
                    indicatorId: items[index].indicator.id,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SeriesRow extends StatelessWidget {
  const _SeriesRow({required this.series, required this.onTap});

  final IndicatorSeries series;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final indicator = series.indicator;
    final points = series.points;
    final latest = points.lastOrNull;
    final abnormal = latest != null && isAbnormal(indicator, latest.value);
    return SurfaceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  indicator.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.ink,
                  ),
                ),
              ),
              Icon(FLucideIcons.chevronRight, size: 17, color: colors.inactive),
            ],
          ),
          const SizedBox(height: 8),
          if (latest != null) ...[
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatNumber(latest.value),
                          style: TextStyle(
                            fontSize: 26,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: abnormal ? colors.danger : colors.ink,
                          ),
                        ),
                      ),
                      if (indicator.unit.isNotEmpty)
                        Text(
                          indicator.unit,
                          style: TextStyle(fontSize: 13, color: colors.muted),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Sparkline(
                  values: [for (final p in points) p.value],
                  color: abnormal ? colors.danger : colors.primary,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${formatDotDate(latest.date)} · 共 ${points.length} 次',
                    style: TextStyle(fontSize: 12.5, color: colors.muted),
                  ),
                ),
                if (points.length > 1)
                  DeltaText(
                    delta: latest.value - points[points.length - 2].value,
                  ),
              ],
            ),
          ] else
            Text('暂无数据', style: TextStyle(fontSize: 13, color: colors.muted)),
        ],
      ),
    );
  }
}

/// 与上次相比的变化：`↑ 0.15` / `↓ 2` / `持平`。
///
/// 只表达方向，不染红绿：指标升高是好是坏因项而异，统一染色会误导。
class DeltaText extends StatelessWidget {
  const DeltaText({super.key, required this.delta, this.inheritColor = false});

  final bool inheritColor;

  final double delta;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rounded = double.parse(delta.toStringAsFixed(4));
    final text = rounded == 0
        ? '持平'
        : '${rounded > 0 ? '↑' : '↓'} ${formatNumber(rounded.abs())}';
    return Text(
      text,
      style: TextStyle(fontSize: 13, color: inheritColor ? null : colors.muted),
    );
  }
}
