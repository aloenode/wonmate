import 'package:flutter/material.dart';
import '../domain/app_controller.dart';
import '../domain/models.dart';
import 'core.dart';
import 'detail_screen.dart';
import 'guide_screen.dart';
import 'home_screen.dart';
import 'plan_screen.dart';
import 'settings_screen.dart';
import 'task_editor.dart';
import 'theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller, required this.openLink});
  final AppController controller;
  final LinkOpener openLink;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  late String _stage;
  late String _profileStage;
  AppController get c => widget.controller;
  @override
  void initState() {
    super.initState();
    _stage = c.profile.stage;
    _profileStage = c.profile.stage;
  }

  void _openTask(PlannedTask task) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          DetailScreen(controller: c, task: task, openLink: widget.openLink),
    ),
  );
  void _settings() => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => SettingsScreen(controller: c)),
  );
  void _openPlan(String stage) => setState(() {
    _stage = stage;
    _tab = 1;
  });
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (_profileStage != c.profile.stage) {
        _profileStage = c.profile.stage;
        _stage = c.profile.stage;
      }
      final wide = constraints.maxWidth >= 850;
      final pages = [
        HomeScreen(
          controller: c,
          openTask: _openTask,
          openPlan: _openPlan,
          openGuides: () => setState(() => _tab = 2),
        ),
        PlanScreen(
          controller: c,
          stage: _stage,
          onStage: (value) => setState(() => _stage = value),
          openTask: _openTask,
          addTask: () => Navigator.push(
            context,
            MaterialPageRoute<String>(
              builder: (_) => TaskEditor(controller: c, initialStage: _stage),
            ),
          ),
        ),
        GuideScreen(controller: c, openTask: _openTask),
      ];
      final labels = [
        c.t('Next', '다음 할 일'),
        c.t('Plan', '내 계획'),
        c.t('Guides', '안내'),
      ];
      const icons = [
        Icons.near_me_outlined,
        Icons.checklist_rounded,
        Icons.menu_book_outlined,
      ];
      return Scaffold(
        appBar: AppBar(
          title: const Brand(),
          actions: [
            if (c.profile.university.isNotEmpty && wide)
              Padding(
                padding: const EdgeInsets.only(right: 18),
                child: Center(
                  child: Text(
                    c.profile.university,
                    style: const TextStyle(fontSize: 13, color: Palette.muted),
                  ),
                ),
              ),
            IconButton(
              key: const ValueKey('open-settings'),
              tooltip: c.t('Your space and settings', '내 공간·설정'),
              onPressed: _settings,
              icon: const Icon(Icons.person_outline_rounded),
            ),
            const SizedBox(width: 10),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (c.recovered)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: InfoNote(
                    c.t(
                      'Recovered the previous saved copy. Recent changes may be missing. Review your plan before editing.',
                      '이전 저장 사본을 복구했습니다. 최근 변경이 없을 수 있으니 수정 전에 계획을 확인하세요.',
                    ),
                    warning: true,
                  ),
                ),
              if (c.error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: InfoNote(
                    c.t(
                      'Could not save. Your last saved plan is unchanged. Try your action again.',
                      '저장하지 못했습니다. 마지막 저장 내용은 유지됩니다. 작업을 다시 시도하세요.',
                    ),
                    warning: true,
                    action: TextButton(
                      onPressed: c.dismissError,
                      child: Text(c.t('Dismiss', '닫기')),
                    ),
                  ),
                ),
              Expanded(
                child: Row(
                  children: [
                    if (wide) ...[
                      NavigationRail(
                        selectedIndex: _tab,
                        onDestinationSelected: (v) => setState(() => _tab = v),
                        labelType: NavigationRailLabelType.all,
                        backgroundColor: Palette.paper,
                        indicatorColor: Palette.mint,
                        destinations: List.generate(
                          3,
                          (i) => NavigationRailDestination(
                            icon: Icon(icons[i]),
                            label: Text(labels[i]),
                          ),
                        ),
                      ),
                      const VerticalDivider(width: 1),
                    ],
                    Expanded(
                      child: IndexedStack(index: _tab, children: pages),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: wide
            ? null
            : DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Palette.line)),
                ),
                child: NavigationBar(
                  selectedIndex: _tab,
                  onDestinationSelected: (v) => setState(() => _tab = v),
                  destinations: List.generate(
                    3,
                    (i) => NavigationDestination(
                      key: ValueKey('nav-$i'),
                      icon: Icon(icons[i]),
                      label: labels[i],
                    ),
                  ),
                ),
              ),
      );
    },
  );
}
