import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../core/theme/app_theme.dart';
import 'app_page_header.dart';
import 'form_widgets.dart';
import 'surface_card.dart';

/// 录入页共用的滚动区与保存栏。随 Scaffold 避开软键盘。
class EditorPage extends StatelessWidget {
  const EditorPage({
    super.key,
    required this.title,
    required this.children,
    required this.busy,
    required this.onSave,
    this.actions,
  });

  final String title;
  final List<Widget> children;
  final bool busy;
  final VoidCallback onSave;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      body: AppTopBar(
        title: title,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        actions: actions,
        bottom: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.lineSoft, width: 0.7)),
          ),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: BottomActionButton(
              label: '保存',
              busy: busy,
              onPressed: onSave,
            ),
          ),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            sliver: SliverList.separated(
              itemCount: children.length,
              itemBuilder: (_, i) => children[i],
              separatorBuilder: (_, _) => const SizedBox(height: 14),
            ),
          ),
        ],
      ),
    );
  }
}

/// 一组相关输入共用一个卡面，字段之间只留细分隔线。
class EditorGroup extends StatelessWidget {
  const EditorGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0)
            Divider(
              height: 1,
              thickness: 0.7,
              indent: 16,
              endIndent: 16,
              color: context.colors.lineSoft,
            ),
          child,
        ],
      ],
    ),
  );
}

/// 卡片内的图标与标题，支持在右边放置小操作。
class EditorHeading extends StatelessWidget {
  const EditorHeading(
    this.title, {
    super.key,
    required this.icon,
    this.trailing,
  });
  final Widget title;
  final IconData icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(icon, size: 18, color: colors.primaryInk),
        const SizedBox(width: 9),
        Expanded(
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colors.ink,
            ),
            child: title,
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class AttachmentActions extends StatelessWidget {
  const AttachmentActions({
    super.key,
    required this.camera,
    required this.gallery,
    this.pdf,
  });
  final VoidCallback camera;
  final VoidCallback gallery;
  final VoidCallback? pdf;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      spacing: 10,
      children: [
        for (final (label, icon, action) in [
          ('拍照', FLucideIcons.camera, camera),
          ('相册', FLucideIcons.image, gallery),
          if (pdf != null) ('PDF', FLucideIcons.fileText, pdf!),
        ])
          Expanded(
            child: Material(
              color: Color.lerp(colors.fill, colors.primarySoft, 0.35),
              shape: context.radii.blockShape(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: action,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Column(
                    children: [
                      Icon(icon, color: colors.primaryInk, size: 21),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: TextStyle(fontSize: 13, color: colors.ink),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
