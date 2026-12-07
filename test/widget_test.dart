import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wonmate/data/state_store.dart';
import 'package:wonmate/domain/app_controller.dart';
import 'package:wonmate/domain/models.dart';
import 'package:wonmate/main.dart';
import 'package:wonmate/ui/detail_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Guide> guides;
  final now = DateTime(2026, 12, 6, 10);
  const ready = StudentProfile(studentType: 'degree', stayLength: 'over90');

  Finder keyed(String value) => find.byKey(ValueKey<String>(value));

  AppController create({
    AppState state = const AppState(profile: ready),
    MemoryStateStore? store,
  }) {
    final controller = AppController(
      guides: guides,
      store: store ?? MemoryStateStore(state),
      state: state,
      clock: () => now,
    );
    addTearDown(controller.dispose);
    return controller;
  }

  Future<void> mount(
    WidgetTester tester,
    AppController controller, {
    LinkOpener? openLink,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      WonmateApp(
        controller: controller,
        openLink: openLink ?? (_) async => true,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      final scrollable = find.byType(Scrollable).last;
      final position = tester.state<ScrollableState>(scrollable).position;
      // A route can retain its prior scroll offset. Locate a lazy target in
      // either direction rather than assuming it must be below the viewport.
      final startingOffset = position.pixels;
      for (
        var attempt = 0;
        attempt < 40 && position.pixels > position.minScrollExtent + 1;
        attempt++
      ) {
        await tester.drag(scrollable, const Offset(0, 600));
        await tester.pumpAndSettle();
      }
      if (startingOffset > position.minScrollExtent + 1) {
        debugPrint(
          'Test driver restored scroll from $startingOffset to ${position.pixels} before locating $finder',
        );
      }
      await tester.scrollUntilVisible(
        finder,
        280,
        maxScrolls: 40,
        scrollable: scrollable,
      );
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  setUpAll(() async {
    final raw =
        jsonDecode(await rootBundle.loadString('assets/data/guides.json'))
            as Map<String, dynamic>;
    guides = (raw['guides'] as List)
        .map((g) => Guide.fromJson(Map<String, dynamic>.from(g as Map)))
        .toList();
  });

  testWidgets(
    'onboarding requires a stage and preserves unknown programme and stay defaults',
    (tester) async {
      final controller = create(state: const AppState());
      await mount(tester, controller);
      expect(
        tester.widget<FilledButton>(keyed('save-profile')).onPressed,
        isNull,
      );
      final dropdowns = tester
          .widgetList<DropdownButtonFormField<String>>(
            find.byType(DropdownButtonFormField<String>),
          )
          .toList();
      expect(dropdowns.map((d) => d.initialValue), ['unknown', 'unknown']);
      await tap(tester, keyed('stage-before'));
      await tap(tester, keyed('save-profile'));
      expect(controller.state.profile, isNotNull);
      expect(controller.profile.studentType, 'unknown');
      expect(controller.profile.stayLength, 'unknown');
      expect(find.text('Your next step.'), findsOneWidget);
      expect(keyed('next-task'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a failed onboarding save keeps user entries available for retry',
    (tester) async {
      final store = MemoryStateStore()..failWrites = true;
      final controller = create(state: const AppState(), store: store);
      await mount(tester, controller);
      await tap(tester, keyed('stage-arrival'));
      await tap(tester, find.text('School and arrival date (optional)'));
      final school = find.widgetWithText(TextField, 'University or school');
      await reveal(tester, school);
      await tester.enterText(school, 'My campus');
      await tap(tester, keyed('save-profile'));
      expect(controller.state.profile, isNull);
      expect(
        find.text('Could not save. Your entries are still here. Try again.'),
        findsOneWidget,
      );
      expect(tester.widget<TextField>(school).controller!.text, 'My campus');
      store.failWrites = false;
      await tap(tester, keyed('save-profile'));
      expect(controller.profile.university, 'My campus');
      expect(controller.profile.stage, 'arrival');
      expect(keyed('next-task'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a next task can be marked done and reopened without implying approval',
    (tester) async {
      final controller = create();
      await mount(tester, controller);
      final id = controller.nextTasks.first.id;
      await tap(tester, keyed('next-task'));
      expect(find.text('Task details'), findsOneWidget);
      expect(keyed('task-primary'), findsOneWidget);
      expect(
        find.text(guides.firstWhere((g) => g.id == id).title.en),
        findsOneWidget,
      );
      expect(
        tester.getRect(keyed('task-primary')).bottom,
        lessThanOrEqualTo(800),
      );
      await tap(tester, keyed('task-primary'));
      expect(controller.state.record(id).status, TaskStatus.done);
      expect(find.text('Reopen task'), findsOneWidget);
      await reveal(
        tester,
        find.text(
          'You record this yourself. It does not confirm an authority’s approval.',
        ),
      );
      expect(
        find.text(
          'You record this yourself. It does not confirm an authority’s approval.',
        ),
        findsOneWidget,
      );
      await tap(tester, keyed('task-primary'));
      expect(controller.state.record(id).status, TaskStatus.todo);
      expect(controller.state.record(id).completedAt, isNull);
      expect(find.text('Mark as done'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'task editing saves notes and a chosen date, then allows the date to be cleared',
    (tester) async {
      final controller = create();
      await mount(tester, controller);
      final id = controller.nextTasks.first.id;
      await tap(tester, keyed('next-task'));
      await tap(tester, keyed('edit-task'));
      await tester.enterText(
        keyed('personal-note'),
        'Ask the international office',
      );
      await tap(tester, find.text('Choose a date'));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('12').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tap(tester, keyed('save-personal-task'));
      expect(controller.state.record(id).note, 'Ask the international office');
      expect(controller.state.record(id).targetDate, DateTime(2026, 12, 12));
      await tap(tester, keyed('edit-task'));
      expect(
        tester.widget<TextField>(keyed('personal-note')).controller!.text,
        'Ask the international office',
      );
      await tap(tester, find.byTooltip('Clear date'));
      await tap(tester, keyed('save-personal-task'));
      expect(controller.state.record(id).targetDate, isNull);
      expect(controller.state.record(id).note, 'Ask the international office');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'plan stage filtering exposes completed work and an actionable empty state',
    (tester) async {
      final controller = create();
      for (final guide in guides.where((g) => g.stage == 'before')) {
        await controller.setStatus(guide.id, TaskStatus.done);
      }
      await mount(tester, controller);
      await tap(tester, keyed('nav-1'));
      expect(find.text('Nothing waiting here.'), findsOneWidget);
      await tap(tester, find.text('Marked done (3)'));
      expect(keyed('task-admission-pack'), findsOneWidget);
      await tap(tester, keyed('task-admission-pack'));
      expect(find.text('Reopen task'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      await tester.pumpAndSettle();
      await tap(tester, keyed('plan-stage-arrival'));
      expect(keyed('task-residence-registration'), findsOneWidget);
      expect(find.text('Nothing waiting here.'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'guide search supports an empty result, reset and Korean keywords',
    (tester) async {
      final controller = create();
      await mount(tester, controller);
      await tap(tester, keyed('nav-2'));
      await tester.enterText(keyed('guide-search'), 'no-such-topic-zzzz');
      await tester.pumpAndSettle();
      expect(find.text('No matching guides yet.'), findsOneWidget);
      await tap(tester, find.text('Show all guides'));
      await reveal(tester, keyed('guide-search'));
      expect(
        tester.widget<TextField>(keyed('guide-search')).controller!.text,
        isEmpty,
      );
      expect(find.text('9 guides'), findsOneWidget);
      await tester.enterText(keyed('guide-search'), '건강보험');
      await tester.pumpAndSettle();
      expect(find.text('1 guides'), findsOneWidget);
      expect(keyed('task-health-coverage'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'profile and language edits update Korean UI while preserving existing planning data',
    (tester) async {
      final controller = create();
      await controller.saveTaskDetails(
        'housing-plan',
        'Room already arranged',
        DateTime(2026, 12, 10),
      );
      await controller.setStatus('housing-plan', TaskStatus.done);
      await mount(tester, controller);
      await tap(tester, keyed('open-settings'));
      await tap(tester, find.text('Language'));
      await tap(tester, find.text('한국어'));
      await tap(tester, keyed('stage-arrival'));
      await tap(tester, keyed('save-profile'));
      expect(controller.locale, 'ko');
      expect(controller.profile.stage, 'arrival');
      expect(find.text('내 공간'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('다음 할 일을, 차근차근.'), findsOneWidget);
      expect(
        controller.state.record('housing-plan').note,
        'Room already arranged',
      );
      expect(
        controller.state.record('housing-plan').targetDate,
        DateTime(2026, 12, 10),
      );
      expect(controller.state.record('housing-plan').status, TaskStatus.done);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '360px screens remain usable at 2x text scale through the core pages',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final controller = create(state: const AppState());
      await mount(tester, controller);
      expect(tester.takeException(), isNull);
      await tap(tester, keyed('stage-arrival'));
      await tap(tester, keyed('save-profile'));
      expect(tester.takeException(), isNull);
      await tap(tester, keyed('next-task'));
      await reveal(tester, keyed('official-source'));
      expect(tester.takeException(), isNull);
      await tap(tester, find.byType(BackButton));
      await tester.pumpAndSettle();
      await tap(tester, keyed('nav-1'));
      expect(tester.takeException(), isNull);
      await tap(tester, keyed('nav-2'));
      await reveal(tester, keyed('guide-search'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'an official-link failure offers feedback and does not complete the task',
    (tester) async {
      final controller = create();
      final opened = <Uri>[];
      await mount(
        tester,
        controller,
        openLink: (uri) async {
          opened.add(uri);
          return false;
        },
      );
      final id = controller.nextTasks.first.id;
      await tap(tester, keyed('next-task'));
      await tap(tester, keyed('official-source'));
      expect(opened.single, guides.firstWhere((g) => g.id == id).source.url);
      expect(
        find.text(
          'Could not open the website. Check your connection or copy the link.',
        ),
        findsOneWidget,
      );
      expect(find.text('Copy link'), findsOneWidget);
      expect(controller.state.record(id).status, TaskStatus.todo);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a personal task can be created, renamed, reassigned and deleted through the UI',
    (tester) async {
      final controller = create();
      await mount(tester, controller);
      await tap(tester, keyed('nav-1'));
      await tap(tester, keyed('add-task'));
      await tester.enterText(keyed('personal-title'), 'Collect dorm key');
      await tester.enterText(keyed('personal-note'), 'Ask reception');
      await tap(tester, keyed('save-personal-task'));
      final id = controller.state.personalTasks.single.id;
      await tap(tester, keyed('task-$id'));
      await tap(tester, keyed('edit-task'));
      await tester.enterText(keyed('personal-title'), 'Collect room key');
      await tap(tester, find.byType(DropdownButtonFormField<String>));
      await tester.tap(find.text('Settling in').last);
      await tester.pumpAndSettle();
      await tap(tester, keyed('save-personal-task'));
      expect(controller.state.personalTasks.single.title, 'Collect room key');
      expect(controller.state.personalTasks.single.stage, 'arrival');
      expect(controller.state.record(id).note, 'Ask reception');
      await tap(tester, find.byType(BackButton));
      await tester.pumpAndSettle();
      await tap(tester, keyed('plan-stage-arrival'));
      await tap(tester, keyed('task-$id'));
      await tap(tester, find.byTooltip('Delete your task'));
      await tester.tap(find.text('Delete task'));
      await tester.pumpAndSettle();
      expect(controller.state.personalTasks, isEmpty);
      expect(controller.state.records.containsKey(id), isFalse);
      expect(keyed('task-$id'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'invalid backup input shows an error and preserves the saved plan and pasted text',
    (tester) async {
      final state = AppState(
        profile: ready,
        records: {'housing-plan': const TaskRecord(note: 'Keep this plan')},
      );
      final store = MemoryStateStore(state);
      final controller = create(state: state, store: store);
      await mount(tester, controller);
      final before = controller.state.encode();
      await tap(tester, keyed('open-settings'));
      await tap(tester, keyed('import-backup'));
      final input = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(input, '{not a WonMate backup');
      await tap(tester, find.text('Restore plan'));
      expect(
        find.text(
          'This is not a valid WonMate backup. Your plan is unchanged.',
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(input).controller!.text,
        '{not a WonMate backup',
      );
      expect(controller.state.encode(), before);
      expect(store.state.encode(), before);
      await tap(tester, find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(controller.state.encode(), before);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'valid backup input replaces the plan through the restore dialog',
    (tester) async {
      final old = AppState(
        profile: ready,
        personalTasks: const [
          PersonalTask(id: 'personal-old', title: 'Old task', stage: 'before'),
        ],
        records: const {'personal-old': TaskRecord(note: 'Old note')},
      );
      final store = MemoryStateStore(old);
      final controller = create(state: old, store: store);
      final incoming = AppState(
        profile: const StudentProfile(
          studentType: 'exchange',
          stayLength: 'over90',
          stage: 'arrival',
          university: 'Restored campus',
        ),
        records: {
          'health-coverage': TaskRecord(
            status: TaskStatus.doing,
            note: 'Check my coverage',
            targetDate: DateTime(2026, 12, 12),
          ),
        },
      );
      await mount(tester, controller);
      await tap(tester, keyed('open-settings'));
      await tap(tester, keyed('import-backup'));
      final input = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(input, incoming.encode());
      await tap(tester, find.text('Restore plan'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(controller.state.encode(), incoming.encode());
      expect(store.state.encode(), incoming.encode());
      await reveal(tester, find.text('Restored campus'));
      expect(find.text('Restored campus'), findsOneWidget);
      expect(controller.state.personalTasks, isEmpty);
      expect(controller.state.records.containsKey('personal-old'), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cancelling deletion leaves the full plan and recovery decision untouched',
    (tester) async {
      final state = AppState(
        profile: ready,
        personalTasks: const [
          PersonalTask(
            id: 'personal-keep',
            title: 'Keep task',
            stage: 'arrival',
          ),
        ],
        records: const {'personal-keep': TaskRecord(note: 'Keep note')},
      );
      final store = MemoryStateStore(state);
      final controller = create(state: state, store: store);
      await mount(tester, controller);
      final before = controller.state.encode();
      await tap(tester, keyed('open-settings'));
      await tap(tester, keyed('reset-plan'));
      expect(find.text('Delete your saved plan?'), findsOneWidget);
      await tap(tester, find.text('Keep my plan'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(controller.state.encode(), before);
      expect(store.state.encode(), before);
      expect(controller.state.personalTasks.single.id, 'personal-keep');
      expect(tester.takeException(), isNull);
    },
  );
}
