import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/ledger_date.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../indicators/application/indicator_range.dart';
import 'record_detail_screen.dart';
import 'record_widgets.dart';
import '../../profiles/presentation/profile_theme.dart';

/// 档案的记录时间线：按月分组，每月一张卡，日期与指标共用一条时间轴。
class RecordsTab extends ConsumerStatefulWidget {
  const RecordsTab({super.key, required this.profileId});

  final String profileId;

  @override
  ConsumerState<RecordsTab> createState() => _RecordsTabState();
}

class _RecordsTabState extends ConsumerState<RecordsTab> {
  static const _all = '全部';

  String _filter = _all;

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(recordsProvider(widget.profileId));
    return records.when(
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
            child: EmptyState(icon: FLucideIcons.notebookPen, title: '还没有记录'),
          );
        }
        final filtered = _filter == _all
            ? items
            : items
                  .where((item) => item.record.recordKind.label == _filter)
                  .toList();
        final groups = <String, List<RecordBundle>>{};
        for (final item in filtered) {
          groups
              .putIfAbsent(item.record.date.substring(0, 7), () => [])
              .add(item);
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.list(
            children: [
              ChoiceChips(
                labels: [
                  _all,
                  for (final kind in RecordKind.values) kind.label,
                ],
                selected: _filter,
                onTap: (value) => setState(() => _filter = value),
              ),
              if (filtered.isEmpty)
                const EmptyState(icon: FLucideIcons.searchX, title: '没有这类记录'),
              for (final entry in groups.entries) ...[
                _MonthHeader(month: entry.key),
                _MonthCard(items: entry.value),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.month});

  /// `yyyy-MM`
  final String month;

  @override
  Widget build(BuildContext context) {
    final year = int.parse(month.substring(0, 4));
    final monthNumber = int.parse(month.substring(5, 7));
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        '$year年$monthNumber月',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: context.colors.ink,
        ),
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.items});

  final List<RecordBundle> items;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            RecordRow(
              bundle: items[i],
              first: i == 0,
              last: i == items.length - 1,
            ),
        ],
      ),
    );
  }
}

/// 时间线上的一条记录：日期栏 + 标题 / 内容 / 指标，有图时右侧挂缩略图。
class RecordRow extends StatelessWidget {
  const RecordRow({
    super.key,
    required this.bundle,
    required this.first,
    required this.last,
  });

  final bool first;
  final bool last;

  final RecordBundle bundle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final record = bundle.record;
    final date = dateFromKey(record.date);
    final images = bundle.attachments
        .where((a) => a.kind == AttachmentKind.image.index)
        .toList();
    final firstThumb = images.isEmpty ? null : images.first.thumbnailPath;
    final title = record.hospital.isNotEmpty
        ? record.hospital
        : record.recordKind.label;
    return TimelineRow(
      day: date.day,
      caption: formatWeekday(date),
      outlined: record.recordKind == RecordKind.checkup,
      first: first,
      last: last,
      onTap: () => Navigator.of(context).push(
        profileRoute<void>(
          record.profileId,
          (_) => RecordDetailScreen(recordId: record.id),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: colors.ink,
                        ),
                      ),
                    ),
                    // 就诊是默认类型，每条都标一遍只是噪音；只标出体检。
                    if (record.recordKind == RecordKind.checkup) ...[
                      const SizedBox(width: 6),
                      RecordKindTag(kind: record.recordKind),
                    ],
                  ],
                ),
                if (record.content.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      record.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: colors.muted,
                      ),
                    ),
                  ),
                if (bundle.indicators.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _IndicatorLine(items: bundle.indicators),
                  ),
              ],
            ),
          ),
          if (firstThumb != null) ...[
            const SizedBox(width: 12),
            LocalThumbnail(relativePath: firstThumb, size: 48),
          ] else if (bundle.attachments.isNotEmpty) ...[
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Icon(
                FLucideIcons.paperclip,
                size: 15,
                color: colors.inactive,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 行内指标：每项一个小块，窄屏允许数值与名称分行，异常的整块标红。
///
/// 体检一次能带几十项，列表里只露前 [_kMaxShown] 项，其余收成「+N」，
/// 完整的在详情页看。
class _IndicatorLine extends StatelessWidget {
  const _IndicatorLine({required this.items});

  final List<RecordIndicator> items;

  static const _kMaxShown = 4;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shown = items.take(_kMaxShown).toList();
    final hidden = items.length - shown.length;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final item in shown) _IndicatorChip(item: item),
        if (hidden > 0)
          _ChipBox(
            background: colors.fill,
            child: Text(
              '+$hidden',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.muted,
              ),
            ),
          ),
      ],
    );
  }
}

class _IndicatorChip extends StatelessWidget {
  const _IndicatorChip({required this.item});

  final RecordIndicator item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = item.value.value;
    final status = rangeStatus(item.indicator, value);
    final abnormal = isAbnormal(item.indicator, value);
    final unit = item.indicator.unit;
    return _ChipBox(
      background: abnormal ? colors.dangerSoft : colors.primarySoft,
      child: Wrap(
        spacing: 5,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            item.indicator.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: abnormal ? colors.danger : colors.muted,
            ),
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: formatNumber(value),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: abnormal ? colors.danger : colors.primaryInk,
                  ),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: abnormal ? colors.danger : colors.muted,
                    ),
                  ),
                if (status == RangeStatus.high || status == RangeStatus.low)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      status == RangeStatus.high
                          ? FLucideIcons.arrowUp
                          : FLucideIcons.arrowDown,
                      size: 13,
                      color: colors.danger,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 指标小块的底：限制宽度，给同一行的其他指标留出空间。
class _ChipBox extends StatelessWidget {
  const _ChipBox({required this.background, required this.child});

  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 200),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: context.radii.chipAll,
        ),
        child: child,
      ),
    );
  }
}
