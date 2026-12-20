import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';

import '../../core/theme/app_motion.dart';
import '../../core/theme/app_theme.dart';
import 'editor_page.dart';

/// 卡片里的录入行。无标题时用紧凑的内嵌样式，适用于数值组合、弹窗。
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.onChange,
    this.label,
    this.icon = FLucideIcons.pencilLine,
    this.hint,
    this.autofocus = false,
    this.keyboardType,
    this.inputFormatters,
    this.multiline = false,
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    this.onTap,
    this.trailing,
    this.emphasis = false,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChange;
  final Widget? label;
  final IconData icon;
  final String? hint;
  final bool autofocus;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool multiline;
  final int? maxLength;
  final int? minLines;
  final int maxLines;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool emphasis;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final compact = widget.label == null;
    final field = TextField(
      controller: widget.controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      onChanged: widget.onChange,
      onTap: widget.onTap,
      keyboardType: widget.multiline
          ? TextInputType.multiline
          : widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      maxLength: widget.maxLength,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      cursorColor: colors.primaryInk,
      style: TextStyle(
        fontSize: widget.emphasis
            ? 30
            : compact
            ? 15
            : 16,
        fontWeight: widget.emphasis ? FontWeight.w600 : FontWeight.w400,
        color: widget.emphasis ? colors.primaryInk : colors.ink,
        height: 1.5,
      ),
      decoration: InputDecoration.collapsed(
        hintText: widget.hint,
        hintStyle: TextStyle(
          color: colors.inactive,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, child) {
        final active = _focus.hasFocus;
        return AnimatedContainer(
          duration: context.motion(const Duration(milliseconds: 160)),
          decoration: BoxDecoration(
            color: active
                ? Color.lerp(colors.surface, colors.primarySoft, 0.42)
                : compact
                ? colors.fill
                : colors.surface,
            borderRadius: compact ? context.radii.blockAll : null,
            border: compact
                ? Border.all(
                    color: active ? colors.primary : Colors.transparent,
                  )
                : Border(
                    left: BorderSide(
                      color: active ? colors.primary : Colors.transparent,
                      width: 3,
                    ),
                  ),
          ),
          child: child,
        );
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _focus.requestFocus,
        child: Padding(
          padding: compact
              ? const EdgeInsets.symmetric(horizontal: 10, vertical: 11)
              : EdgeInsets.fromLTRB(
                  13,
                  widget.trailing == null ? 16 : 8,
                  16,
                  14,
                ),
          child: compact
              ? field
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EditorHeading(
                      widget.label!,
                      icon: widget.icon,
                      trailing: widget.trailing,
                    ),
                    SizedBox(height: widget.trailing == null ? 8 : 4),
                    field,
                  ],
                ),
        ),
      ),
    );
  }
}
