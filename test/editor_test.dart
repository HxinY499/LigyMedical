import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ligy_medical/app/app.dart';
import 'package:ligy_medical/core/appearance/appearance.dart';
import 'package:ligy_medical/core/backup/backup_service.dart';
import 'package:ligy_medical/core/database/app_database.dart';
import 'package:ligy_medical/core/providers.dart';
import 'package:ligy_medical/core/theme/app_theme.dart';
import 'package:ligy_medical/features/profiles/presentation/profile_avatar.dart';

Future<void> _settle(WidgetTester tester) async {
  // 等待内存数据库的订阅更新，再跑完页面转场。
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 16)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<AppDatabase> _start(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 795);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.runAsync(
    () => db.upsertProfile(
      id: 'one',
      name: '小夏',
      colorIndex: 2,
      injectionEnabled: false,
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        appearanceProvider.overrideWith(
          () => AppearanceController.seeded(AppearanceConfig.initial),
        ),
      ],
      child: const LigyMedicalApp(),
    ),
  );
  await _settle(tester);
  return db;
}

void main() {
  test('自选色与快捷色互不占用编码，边界值可还原', () {
    for (final (i, accent) in kProfileAccents.indexed) {
      expect(profileAccent(i), accent);
      expect(isCustomProfileColor(i), isFalse);
    }
    for (final hue in [0, 1, 179, 360]) {
      for (final saturation in [25, 63, 100]) {
        final index = customProfileIndex(hue, saturation);
        expect(isCustomProfileColor(index), isTrue);
        expect(profileAccent(index).hue, hue);
        expect(profileAccent(index).saturation, saturation / 100);
      }
    }
  });

  testWidgets('新建档案后重新编辑，调色板可微调、取消，不影响另一份档案', (tester) async {
    final db = await _start(tester);
    await tester.tap(find.byTooltip('新建档案'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField), '小满');
    await tester.tap(find.text('调色板'));
    await _settle(tester);
    final spectrum = find.byKey(const ValueKey('profile-spectrum'));
    await tester.tap(spectrum);
    await tester.pump();
    expect(find.text('180°'), findsOneWidget);
    expect(find.text('63%'), findsOneWidget);
    await tester.drag(spectrum, const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(find.text('35%'), findsOneWidget);
    await tester.tap(find.byTooltip('提高色相'));
    await tester.tap(find.byTooltip('降低饱和度'));
    await tester.pump();
    expect(find.text('181°'), findsOneWidget);
    expect(find.text('34%'), findsOneWidget);
    await tester.tap(find.text('使用此颜色'));
    await _settle(tester);
    expect(tester.testTextInput.isVisible, isFalse);
    final expected = customProfileIndex(181, 34);
    expect(
      tester.element(find.text('档案主题色')).colors.primary,
      profileColor(expected, Brightness.light),
    );
    await tester.tap(find.text('保存'));
    await _settle(tester);
    final snapshot = await tester.runAsync(db.exportSnapshot);
    expect(
      snapshot!.profiles.firstWhere((p) => p.name == '小满').colorIndex,
      expected,
    );
    expect(snapshot.profiles.firstWhere((p) => p.id == 'one').colorIndex, 2);
    final restored = DataSnapshot.fromJson(
      snapshot.toJson(),
      version: BackupService.formatVersion,
    );
    expect(
      restored.profiles.firstWhere((p) => p.name == '小满').colorIndex,
      expected,
    );
    await tester.tap(find.text('小满').last);
    await _settle(tester);
    await tester.tap(find.byTooltip('编辑档案'));
    await _settle(tester);
    await tester.tap(find.text('调色板'));
    await _settle(tester);
    expect(find.text('181°'), findsOneWidget);
    expect(find.text('34%'), findsOneWidget);
    await tester.tap(spectrum);
    await tester.tap(find.byTooltip('取消'));
    await _settle(tester);
    expect(
      tester.element(find.text('档案主题色')).colors.primary,
      profileColor(expected, Brightness.light),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('切换体检保留输入，键盘弹出时可保存指标与内容', (tester) async {
    final db = await _start(tester);
    await tester.tap(find.text('小夏').last);
    await _settle(tester);
    await tester.tap(find.byTooltip('新建记录'));
    await _settle(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '体检中心');
    await tester.enterText(fields.at(1), '常规检查');
    await tester.tap(find.text('体检'));
    await _settle(tester);
    expect(find.text('体检机构'), findsOneWidget);
    await tester.tap(find.text('新指标'));
    await _settle(tester);
    await tester.enterText(fields.at(2), '体重');
    await tester.enterText(fields.at(3), '62.5');
    await tester.enterText(fields.at(4), 'kg');
    tester.view.viewInsets = const FakeViewPadding(bottom: 290);
    await _settle(tester);
    expect(tester.getBottomRight(find.text('保存')).dy, lessThan(795 - 290));
    await tester.tap(find.text('保存'));
    await _settle(tester);
    final saved = await tester.runAsync(db.exportSnapshot);
    expect(saved!.records.single.recordKind, RecordKind.checkup);
    expect(saved.records.single.hospital, '体检中心');
    expect(saved.records.single.content, '常规检查');
    expect(saved.indicators.single.unit, 'kg');
    expect(saved.indicatorValues.single.value, 62.5);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
