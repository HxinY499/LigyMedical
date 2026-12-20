import 'package:flutter/material.dart';

import '../../../core/theme/app_accent.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/color_shift.dart';

/// 档案可选的标识色，同时就是进入该档案后的主题色。顺序即存库下标，只能往后追加。
const kProfileAccents = [
  AccentChoice.preset(AppAccent.blue),
  AccentChoice.preset(AppAccent.orange),
  AccentChoice.preset(AppAccent.teal),
  AccentChoice.custom(hue: 140, saturation: 0.5),
  AccentChoice.preset(AppAccent.purple),
  AccentChoice.preset(AppAccent.pink),
  AccentChoice.preset(AppAccent.indigo),
  AccentChoice.custom(hue: 30, saturation: 0.6),
];

/// 保留原来的预设序号。自选色在独立区间按 1° 和 1% 存成一个整数，
/// 沿用现有 colorIndex 字段和备份格式，给未来的预设留出空间。
const _customBase = 1000000;
const _hueStride = 1000;

int customProfileIndex(int hue, int saturation) =>
    _customBase +
    hue.clamp(0, 360) * _hueStride +
    saturation.clamp((kAccentMinSaturation * 100).round(), 100);

bool isCustomProfileColor(int index) {
  final code = index - _customBase;
  final saturation = code % _hueStride;
  return code >= 0 &&
      code ~/ _hueStride <= 360 &&
      saturation >= kAccentMinSaturation * 100 &&
      saturation <= 100;
}

AccentChoice profileAccent(int index) {
  if (isCustomProfileColor(index)) {
    final code = index - _customBase;
    return AccentChoice.custom(
      hue: (code ~/ _hueStride).toDouble(),
      saturation: (code % _hueStride) / 100,
    );
  }
  return kProfileAccents[index.clamp(0, kProfileAccents.length - 1)];
}

String profileColorName(int index) => isCustomProfileColor(index)
    ? '自选'
    : profileAccent(index).preset?.label ?? (index == 3 ? '绿' : '棕');

Color profileColor(int index, Brightness brightness) =>
    profileAccent(index).primaryOf(brightness);

/// 头像与档案选色同源，首字在深浅主题下都保持可读。
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    required this.colorIndex,
    this.size = 46,
  });

  final String name;
  final int colorIndex;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = profileColor(colorIndex, colors.brightness);
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.lerp(colors.surface, color, colors.isDark ? 0.22 : 0.14),
      ),
      alignment: Alignment.center,
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            initial,
            style: TextStyle(
              fontSize: size * 0.42,
              fontWeight: FontWeight.w600,
              color: withRelativeLuminance(color, colors.isDark ? 0.65 : 0.11),
            ),
          ),
        ),
      ),
    );
  }
}
