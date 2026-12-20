import 'package:flutter/material.dart';

import '../../../core/theme/app_accent.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/color_shift.dart';

/// 档案可选的标识色，同时就是进入该档案后的主题色。顺序即存库下标，只能往后追加。
///
/// 全部取「能当主题色用」的颜色：LigyTally 的六个预设（浅 / 深两支分别为白底和深底
/// 挑过），再加两支按预设平均亮度钉住的自选色。不收黄色、灰色这类主色——
/// 黄底按钮压不住白字，灰色分不出选中态。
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

AccentChoice profileAccent(int index) =>
    kProfileAccents[index.clamp(0, kProfileAccents.length - 1)];

String profileColorName(int index) =>
    profileAccent(index).preset?.label ?? (index == 3 ? '绿' : '棕');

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
