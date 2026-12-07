import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wonmate/data/state_store.dart';
import 'package:wonmate/domain/app_controller.dart';
import 'package:wonmate/domain/models.dart';
import 'package:wonmate/main.dart';
import 'package:wonmate/ui/theme.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const testKey = 'wonmate.integration.20261206';
  final clock = DateTime(2026, 12, 6, 10);
  final target = DateTime(2026, 12, 12);

  Finder keyed(String value) => find.byKey(ValueKey<String>(value));

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      final scrollable = find.byType(Scrollable).last;
      final position = tester.state<ScrollableState>(scrollable).position;
      for (
        var i = 0;
        i < 40 && position.pixels > position.minScrollExtent + 1;
        i++
      ) {
        await tester.drag(scrollable, const Offset(0, 600));
        await tester.pumpAndSettle();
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

  Future<void> waitFor(WidgetTester tester, bool Function() condition) async {
    // The real preferences plugin may finish after a frame has settled.
    // Wait for the observable saved state, with a bounded real-I/O wait.
    await tester.runAsync(() async {
      final end = DateTime.now().add(const Duration(seconds: 20));
      while (!condition() && DateTime.now().isBefore(end)) {
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
    });
    await tester.pumpAndSettle();
    expect(
      condition(),
      isTrue,
      reason: 'The requested persisted UI action did not finish.',
    );
  }

  testWidgets(
    'real local storage survives onboarding, task edits and controller recreation',
    (tester) async {
      // Never clear or read wonmate.state.v1: this test owns only these two keys.
      final store = PreferencesStateStore(key: testKey);
      AppController? controller;
      AppController? reloaded;
      await store.clear();
      try {
        final loaded = await AppController.load(store);
        controller = AppController(
          guides: loaded.guides,
          store: store,
          state: loaded.state,
          recovered: loaded.recovered,
          clock: () => clock,
        );
        loaded.dispose();
        final app = controller;
        expect(app.state.profile, isNull);
        await tester.pumpWidget(
          WonmateApp(controller: app, openLink: (_) async => false),
        );
        await tester.pumpAndSettle();

        await tap(tester, keyed('stage-before'));
        await tap(tester, keyed('save-profile'));
        await waitFor(tester, () => app.state.profile != null && !app.busy);
        expect(app.profile.studentType, 'unknown');
        expect(app.profile.stayLength, 'unknown');
        final id = app.nextTasks.first.id;
        final guide = app.guides.firstWhere((g) => g.id == id);

        await tap(tester, keyed('next-task'));
        expect(find.text(guide.title.en), findsOneWidget);
        await reveal(tester, keyed('official-source'));
        expect(find.text(guide.source.title), findsOneWidget);
        expect(guide.source.url.scheme, 'https');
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
        await waitFor(
          tester,
          () => app.state.record(id).status == TaskStatus.done && !app.busy,
        );
        expect(find.text('Reopen task'), findsOneWidget);
        await tap(tester, find.widgetWithText(SnackBarAction, 'Undo'));
        await waitFor(
          tester,
          () => app.state.record(id).status == TaskStatus.todo && !app.busy,
        );
        expect(app.state.record(id).completedAt, isNull);

        await tap(tester, keyed('edit-task'));
        await tester.enterText(
          keyed('personal-note'),
          'Integration-only note: ask the office',
        );
        await tap(tester, find.text('Choose a date'));
        expect(find.byType(DatePickerDialog), findsOneWidget);
        await tester.tap(find.text('12').last);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        await tap(tester, keyed('save-personal-task'));
        await waitFor(
          tester,
          () =>
              app.state.record(id).note ==
                  'Integration-only note: ask the office' &&
              app.state.record(id).targetDate == target &&
              !app.busy,
        );
        final saved = app.state.encode();

        // Recreate both the root widget and storage/controller instances. This
        // checks the real plugin rather than retaining an in-memory controller.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        app.dispose();
        controller = null;
        final freshStore = PreferencesStateStore(key: testKey);
        reloaded = await AppController.load(freshStore);
        final restored = reloaded;
        expect(restored.recovered, isFalse);
        expect(restored.state.encode(), saved);
        await tester.pumpWidget(
          WonmateApp(controller: restored, openLink: (_) async => false),
        );
        await tester.pumpAndSettle();
        expect(restored.nextTasks.first.id, id);
        await tap(tester, keyed('next-task'));
        await reveal(
          tester,
          find.text('Integration-only note: ask the office'),
        );
        expect(
          find.text('Integration-only note: ask the office'),
          findsOneWidget,
        );
        expect(find.text(restored.dateLabel(target)), findsOneWidget);
        expect(restored.state.record(id).status, TaskStatus.todo);
        expect(restored.state.record(id).completedAt, isNull);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        controller?.dispose();
        reloaded?.dispose();
        // Removes only wonmate.integration.20261206 and its .previous snapshot.
        await PreferencesStateStore(key: testKey).clear();
      }
    },
  );
}
