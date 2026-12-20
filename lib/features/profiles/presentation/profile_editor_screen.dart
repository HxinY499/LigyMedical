import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/preferences/default_profile.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import 'profile_palette.dart';
import 'profile_theme.dart';

class ProfileEditorScreen extends ConsumerStatefulWidget {
  const ProfileEditorScreen({super.key, this.profile});

  /// null 表示新建。
  final ProfileEntry? profile;

  @override
  ConsumerState<ProfileEditorScreen> createState() =>
      _ProfileEditorScreenState();
}

class _ProfileEditorScreenState extends ConsumerState<ProfileEditorScreen> {
  late final TextEditingController _name = TextEditingController(
    text: widget.profile?.name ?? '',
  );
  late int _colorIndex = widget.profile?.colorIndex ?? 0;
  late bool _injection = widget.profile?.injectionEnabled ?? false;
  bool _saving = false;

  bool get _editing => widget.profile != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      showAppToast(context, message: '请填写称呼', level: AppToastLevel.error);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(databaseProvider)
          .upsertProfile(
            id: widget.profile?.id ?? const Uuid().v4(),
            name: name,
            colorIndex: _colorIndex,
            injectionEnabled: _injection,
          );
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppToast(
        context,
        message: '保存失败',
        description: '$error',
        level: AppToastLevel.error,
      );
    }
  }

  Future<void> _delete() async {
    final profile = widget.profile!;
    final confirmed = await showAppConfirmDialog(
      context,
      message: '删除「${profile.name}」的档案？\n所有记录、指标和注射记录都会一起删除，无法恢复。',
      confirmLabel: '删除',
    );
    if (!confirmed || !mounted) return;
    await ref.read(recordServiceProvider).deleteProfile(profile.id);
    if (ref.read(defaultProfileProvider) == profile.id) {
      await ref.read(defaultProfileProvider.notifier).set(null);
    }
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  /// 整页套在当前选中的标识色里：边选颜色边能看到进入档案后的主题色。
  @override
  Widget build(BuildContext context) {
    return ProfileTheme(
      colorIndex: _colorIndex,
      child: Builder(builder: _buildPage),
    );
  }

  Widget _buildPage(BuildContext context) {
    final colors = context.colors;
    return EditorPage(
      title: _editing ? '编辑档案' : '新建档案',
      busy: _saving,
      onSave: _save,
      children: [
        EditorGroup(
          children: [
            ValueListenableBuilder(
              valueListenable: _name,
              builder: (context, value, _) =>
                  ProfilePreview(name: value.text.trim(), index: _colorIndex),
            ),
            AppTextField(
              controller: _name,
              label: const Text('称呼'),
              icon: FLucideIcons.userRound,
              hint: '输入姓名或昵称',
              autofocus: !_editing,
            ),
          ],
        ),
        ProfilePalette(
          name: _name,
          index: _colorIndex,
          onChanged: (index) => setState(() => _colorIndex = index),
        ),
        SurfaceCard(
          onTap: () => setState(() => _injection = !_injection),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EditorHeading(
                      Text('注射记录'),
                      icon: FLucideIcons.syringe,
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '用列表和日历查看定期注射记录',
                      style: TextStyle(fontSize: 13, color: colors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AppSwitch(
                value: _injection,
                onChange: (value) => setState(() => _injection = value),
              ),
            ],
          ),
        ),
        if (_editing)
          Center(
            child: TextButton.icon(
              onPressed: _saving ? null : _delete,
              icon: const Icon(FLucideIcons.trash2, size: 16),
              label: const Text('删除档案'),
              style: TextButton.styleFrom(foregroundColor: colors.danger),
            ),
          ),
      ],
    );
  }
}
