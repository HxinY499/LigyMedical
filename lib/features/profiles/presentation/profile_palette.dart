import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../../core/theme/app_accent.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/color_shift.dart';
import '../../../shared/widgets/app_widgets.dart';
import 'profile_avatar.dart';

/// 选色时只预览当前编辑的档案，不写入全局外观。
class ProfilePreview extends StatelessWidget {
  const ProfilePreview({super.key, required this.name, required this.index});

  final String name;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = profileColor(index, colors.brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            withRelativeLuminance(color, colors.isDark ? 0.05 : 0.08),
            withRelativeLuminance(
              rotateHue(color, -12),
              colors.isDark ? 0.11 : 0.16,
            ),
          ],
        ),
      ),
      child: CustomPaint(
        painter: const _Waves(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          child: Row(
            children: [
              CircleAvatar(
                radius: 29,
                backgroundColor: Colors.white.withValues(alpha: 0.19),
                child: name.isEmpty
                    ? const Icon(
                        FLucideIcons.userRound,
                        color: Colors.white,
                        size: 27,
                      )
                    : ProfileAvatar(name: name, colorIndex: index, size: 50),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '健康档案',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name.isEmpty ? '你的称呼' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Waves extends CustomPainter {
  const _Waves();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x32FFFFFF);
    final w = size.width, h = size.height;
    for (var i = 0; i < 14; i++) {
      final path = Path()
        ..moveTo(w * .34 + i * 8, h + 2)
        ..cubicTo(
          w * .81,
          h * .87 + i * 3,
          w * .62 + i * 8,
          -h * .1 + i * 5,
          w + 2,
          12 + i * 6,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_Waves oldDelegate) => false;
}

class ProfilePalette extends StatelessWidget {
  const ProfilePalette({
    super.key,
    required this.index,
    required this.name,
    required this.onChanged,
  });

  final int index;
  final TextEditingController name;
  final ValueChanged<int> onChanged;

  Future<void> _open(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.surface,
      shape: context.radii.sheetTopShape,
      builder: (_) => _PaletteSheet(index: index, name: name.text.trim()),
    );
    if (picked != null && context.mounted) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final custom = isCustomProfileColor(index);
    return EditorGroup(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 17, 12, 10),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: EditorHeading(
                  const Text('档案主题色'),
                  icon: FLucideIcons.palette,
                  trailing: Text(
                    '${profileColorName(index)}色',
                    style: TextStyle(color: colors.primaryInk, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 8 * 40 ? 8 : 4;
                  return Wrap(
                    children: [
                      for (var i = 0; i < kProfileAccents.length; i++)
                        SizedBox(
                          width: constraints.maxWidth / columns,
                          height: 48,
                          child: Semantics(
                            selected: index == i,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              tooltip: '${profileColorName(i)}色',
                              onPressed: () => onChanged(i),
                              icon: AnimatedContainer(
                                duration: context.motion(
                                  const Duration(milliseconds: 150),
                                ),
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    width: 2,
                                    color: index == i
                                        ? colors.primary
                                        : Colors.transparent,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 14,
                                  backgroundColor: profileColor(
                                    i,
                                    colors.brightness,
                                  ),
                                  child: index == i
                                      ? Icon(
                                          FLucideIcons.check,
                                          size: 17,
                                          color: colors.onPrimary,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        for (var i = 0; i <= 360; i += 60)
                          HSLColor.fromAHSL(
                            1,
                            i.toDouble(),
                            0.74,
                            0.61,
                          ).toColor(),
                      ],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: CircleAvatar(
                    radius: 7,
                    backgroundColor: colors.surface,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '调色板',
                    style: TextStyle(fontSize: 15, color: colors.ink),
                  ),
                ),
                if (custom) ...[
                  CircleAvatar(radius: 10, backgroundColor: colors.primary),
                  const SizedBox(width: 6),
                ],
                Text(
                  custom ? '已选用' : '自定义颜色',
                  style: TextStyle(
                    color: custom ? colors.primaryInk : colors.muted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: colors.inactive,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PaletteSheet extends StatefulWidget {
  const _PaletteSheet({required this.index, required this.name});
  final int index;
  final String name;

  @override
  State<_PaletteSheet> createState() => _PaletteSheetState();
}

class _PaletteSheetState extends State<_PaletteSheet> {
  late int _hue = profileAccent(widget.index).hue.round();
  late int _saturation = (profileAccent(widget.index).saturation * 100).round();
  final _min = (kAccentMinSaturation * 100).round();

  @override
  Widget build(BuildContext context) {
    final index = customProfileIndex(_hue, _saturation);
    final colors = context.colors;
    final color = profileColor(index, colors.brightness);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    '调色板',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  tooltip: '取消',
                  color: colors.muted,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(FLucideIcons.x, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: context.radii.cardAll,
              child: ProfilePreview(name: widget.name, index: index),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                const height = 166.0;
                void pick(Offset point) {
                  setState(() {
                    _hue = (point.dx / width * 360).round().clamp(0, 360);
                    _saturation = (100 - point.dy / height * (100 - _min))
                        .round()
                        .clamp(_min, 100);
                  });
                }

                return GestureDetector(
                  key: const ValueKey('profile-spectrum'),
                  onTapUp: (event) => pick(event.localPosition),
                  // 分开接管两轴，避免纵向拖选时底部弹层先响应下滑关闭。
                  onVerticalDragStart: (event) => pick(event.localPosition),
                  onVerticalDragUpdate: (event) => pick(event.localPosition),
                  onHorizontalDragStart: (event) => pick(event.localPosition),
                  onHorizontalDragUpdate: (event) => pick(event.localPosition),
                  child: SizedBox(
                    height: height,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: ClipRRect(
                              borderRadius: context.radii.blockAll,
                              child: CustomPaint(
                                painter: _Spectrum(colors.brightness),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: width * _hue / 360 - 13,
                          top: height * (100 - _saturation) / (100 - _min) - 13,
                          child: Container(
                            height: 26,
                            width: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: const [
                                BoxShadow(color: Colors.black38, blurRadius: 5),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            _FineTune(
              label: '色相',
              value: _hue,
              suffix: '°',
              min: 0,
              max: 360,
              onChanged: (value) => setState(() => _hue = value),
            ),
            _FineTune(
              label: '饱和度',
              value: _saturation,
              suffix: '%',
              min: _min,
              max: 100,
              onChanged: (value) => setState(() => _saturation = value),
            ),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: withRelativeLuminance(color, 0.12),
                foregroundColor: Colors.white,
                shape: context.radii.blockShape(),
              ),
              onPressed: () => Navigator.pop(context, index),
              child: const Text(
                '使用此颜色',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FineTune extends StatelessWidget {
  const _FineTune({
    required this.label,
    required this.value,
    required this.suffix,
    required this.min,
    required this.max,
    required this.onChanged,
  });
  final String label;
  final String suffix;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(fontSize: 15, color: context.colors.ink),
        ),
      ),
      IconButton(
        tooltip: '降低$label',
        color: context.colors.ink,
        onPressed: value <= min ? null : () => onChanged(value - 1),
        icon: const Icon(FLucideIcons.minus, size: 18),
      ),
      SizedBox(
        width: 70,
        child: Text(
          '$value$suffix',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: context.colors.ink),
        ),
      ),
      IconButton(
        tooltip: '提高$label',
        color: context.colors.ink,
        onPressed: value >= max ? null : () => onChanged(value + 1),
        icon: const Icon(FLucideIcons.plus, size: 18),
      ),
    ],
  );
}

/// 按档案实际明度取样。背景只在切换明暗模式时重绘，拖动只更新选点和预览。
class _Spectrum extends CustomPainter {
  const _Spectrum(this.brightness);
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    // 用颜色网格插值，避免在高饱和度的绿色、黄色附近出现亮度跳变。
    const columns = 60, rows = 5;
    final positions = <Offset>[];
    final colors = <Color>[];
    final indices = <int>[];
    for (var y = 0; y <= rows; y++) {
      for (var x = 0; x <= columns; x++) {
        positions.add(Offset(size.width * x / columns, size.height * y / rows));
        colors.add(
          customAccentPrimary(
            hue: 360 * x / columns,
            saturation: 1 - (1 - kAccentMinSaturation) * y / rows,
            brightness: brightness,
          ),
        );
        if (x == columns || y == rows) continue;
        final top = y * (columns + 1) + x;
        final bottom = top + columns + 1;
        indices.addAll([top, top + 1, bottom, bottom, top + 1, bottom + 1]);
      }
    }
    final mesh = ui.Vertices(
      ui.VertexMode.triangles,
      positions,
      colors: colors,
      indices: indices,
    );
    canvas.drawVertices(mesh, BlendMode.src, Paint());
    mesh.dispose();
  }

  @override
  bool shouldRepaint(_Spectrum oldDelegate) =>
      brightness != oldDelegate.brightness;
}
