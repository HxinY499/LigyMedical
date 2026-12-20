import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../indicators/presentation/indicator_edit_screen.dart';
import '../../indicators/presentation/indicator_screen.dart';
import '../../indicators/presentation/indicators_tab.dart';
import '../../injections/presentation/drug_list_screen.dart';
import '../../injections/presentation/injection_editor_screen.dart';
import '../../injections/presentation/injection_plan_screen.dart';
import '../../injections/presentation/injections_tab.dart';
import '../../records/presentation/record_editor_screen.dart';
import '../../records/presentation/records_tab.dart';
import 'profile_avatar.dart';
import 'profile_editor_screen.dart';
import 'profile_theme.dart';

enum ProfileTab {
  records('记录', FLucideIcons.notebookText, '新建记录'),
  indicators('指标', FLucideIcons.chartLine, '新建指标'),
  injections('注射', FLucideIcons.syringe, '记录注射');

  const ProfileTab(this.label, this.icon, this.action);
  final IconData icon;
  final String action;
  final String label;
}

/// 单个档案：记录 / 指标 / 注射三个视图。
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, required this.profileId});

  final String profileId;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final PageController _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// 点标签：页面滑过去，标签在 [PageView.onPageChanged] 里跟着更新。
  void _goTo(int index) {
    // 跨过中间页时直接切换，避免短暂显示错误的新增操作。
    final skipPage = (index - _index).abs() > 1;
    setState(() => _index = index);
    final duration = context.motion(const Duration(milliseconds: 260));
    if (skipPage || duration == Duration.zero) {
      _pages.jumpToPage(index);
      return;
    }
    _pages.animateToPage(index, duration: duration, curve: Curves.easeOutCubic);
  }

  void _addRecord() {
    Navigator.of(context).push(
      profileRoute<void>(
        widget.profileId,
        (_) => RecordEditorScreen(profileId: widget.profileId),
      ),
    );
  }

  /// 新建指标后直接进入它，接着就能添加数值。
  Future<void> _addIndicator() async {
    final navigator = Navigator.of(context);
    final id = await navigator.push<String>(
      profileRoute<String>(
        widget.profileId,
        (_) => IndicatorEditScreen(profileId: widget.profileId),
      ),
    );
    if (id == null || !mounted) return;
    navigator.push(
      profileRoute<void>(
        widget.profileId,
        (_) => IndicatorScreen(profileId: widget.profileId, indicatorId: id),
      ),
    );
  }

  void _addInjection() {
    Navigator.of(context).push(
      profileRoute<void>(
        widget.profileId,
        (_) => InjectionEditorScreen(profileId: widget.profileId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(profileProvider(widget.profileId));
    final profile = async.value;
    if (profile == null) {
      return Scaffold(
        body: AppTopBar(
          title: '',
          slivers: [
            if (!async.isLoading)
              const SliverToBoxAdapter(
                child: EmptyState(icon: FLucideIcons.userX, title: '档案不存在'),
              ),
          ],
        ),
      );
    }
    final tabs = [
      ProfileTab.records,
      ProfileTab.indicators,
      if (profile.injectionEnabled) ProfileTab.injections,
    ];
    // 关掉注射模块后，停在注射页的状态要退回记录页。
    if (_index >= tabs.length) {
      _index = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pages.hasClients) _pages.jumpToPage(0);
      });
    }
    final tab = tabs[_index];
    final colors = context.colors;
    return Scaffold(
      body: Material(
        color: context.colors.canvas,
        child: Column(
          children: [
            // 身份和编辑入口固定，下面的各页独立滚动。
            CustomScrollView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              slivers: [
                AppHeaderSliver(
                  content: Row(
                    children: [
                      ProfileAvatar(
                        name: profile.name,
                        colorIndex: profile.colorIndex,
                        size: 34,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: kAppHeaderTitleStyle(colors),
                        ),
                      ),
                    ],
                  ),
                  showBack: Navigator.of(context).canPop(),
                  collapsible: false,
                  actions: [
                    if (tab == ProfileTab.injections)
                      AppHeaderAction(
                        icon: FLucideIcons.pill,
                        tooltip: '药品',
                        onTap: () => Navigator.of(context).push(
                          profileRoute<void>(
                            profile.id,
                            (_) => DrugListScreen(profileId: profile.id),
                          ),
                        ),
                      ),
                    if (tab == ProfileTab.injections)
                      AppHeaderAction(
                        icon: FLucideIcons.calendarCog,
                        tooltip: '注射计划',
                        onTap: () => Navigator.of(context).push(
                          profileRoute<void>(
                            profile.id,
                            (_) => InjectionPlanScreen(
                              profileId: profile.id,
                              plan: ref
                                  .read(injectionPlanProvider(profile.id))
                                  .value,
                            ),
                          ),
                        ),
                      ),
                    AppHeaderAction(
                      icon: FLucideIcons.userPen,
                      tooltip: '编辑档案',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ProfileEditorScreen(profile: profile),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (index) => setState(() => _index = index),
                children: [
                  for (final page in tabs)
                    _KeepAlivePage(
                      child: CustomScrollView(
                        slivers: [
                          const SliverToBoxAdapter(child: SizedBox(height: 12)),
                          switch (page) {
                            ProfileTab.records => RecordsTab(
                              profileId: profile.id,
                            ),
                            ProfileTab.indicators => IndicatorsTab(
                              profileId: profile.id,
                            ),
                            ProfileTab.injections => InjectionsTab(
                              profileId: profile.id,
                            ),
                          },
                          const SliverToBoxAdapter(child: SizedBox(height: 24)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _ProfileBar(
        tabs: tabs,
        selected: tab,
        onSelect: _goTo,
        onAdd: switch (tab) {
          ProfileTab.records => _addRecord,
          ProfileTab.injections => _addInjection,
          ProfileTab.indicators => _addIndicator,
        },
      ),
    );
  }
}

/// 把当前页的新增操作放在导航旁边，滚动时不会遮住最后一条记录。
class _ProfileBar extends StatelessWidget {
  const _ProfileBar({
    required this.tabs,
    required this.selected,
    required this.onSelect,
    required this.onAdd,
  });

  final List<ProfileTab> tabs;
  final ProfileTab selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      child: SafeArea(
        top: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.lineSoft)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 16, 8),
            child: Row(
              children: [
                for (final tab in tabs)
                  Expanded(
                    child: Semantics(
                      selected: selected == tab,
                      button: true,
                      child: InkWell(
                        onTap: () => onSelect(tabs.indexOf(tab)),
                        borderRadius: context.radii.blockAll,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: context.motion(
                                const Duration(milliseconds: 160),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 4,
                              ),
                              decoration: ShapeDecoration(
                                color: selected == tab
                                    ? colors.primarySoft
                                    : Colors.transparent,
                                shape: const StadiumBorder(),
                              ),
                              child: Icon(
                                tab.icon,
                                size: 21,
                                color: selected == tab
                                    ? colors.primaryInk
                                    : colors.muted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tab.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: selected == tab
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: selected == tab
                                    ? colors.primaryInk
                                    : colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 10),
                AppFab(
                  tooltip: selected.action,
                  onPressed: onAdd,
                  extended: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 让翻走的页面保留状态（滚动位置、筛选、列表 / 日历视图），翻回来还在原处。
class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
