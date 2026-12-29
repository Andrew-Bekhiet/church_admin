import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/unsaved_changes_guard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../utils.dart';
import '../../support/tap_key.dart';

void main() {
  const editor = ValueKey(#editor);
  const open = ValueKey(#open);

  late RecordingAnalyticsProvider analytics;
  late List<Future<Object?>> results;

  Future<void> openEditor(
    WidgetTester tester, {
    required bool hasUnsavedChanges,
    bool isSaving = false,
    LeavingWords? words,
  }) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              key: open,
              onPressed: () => results.add(
                Navigator.of(context).push<Object?>(
                  MaterialPageRoute<Object?>(
                    builder: (context) => UnsavedChangesGuard(
                      hasUnsavedChanges: hasUnsavedChanges,
                      isSaving: isSaving,
                      words:
                          words ?? LeavingWords.ruleEditor(isSaving: isSaving),
                      child: const Scaffold(key: editor),
                    ),
                  ),
                ),
              ),
              child: const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
    await tester.tapKey(open);
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  setUp(() {
    analytics = RecordingAnalyticsProvider();
    results = [];
    initGlobalProviderContainer([
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([analytics], FakeLoggingService()),
      ),
    ]);
  });

  tearDown(defaultTearDown);

  group('UnsavedChangesGuard', () {
    testWidgets('with nothing changed back closes the editor at once', (
      tester,
    ) async {
      await openEditor(tester, hasUnsavedChanges: false);

      await goBack(tester);

      expect(find.byKey(editor), findsNothing);
    });

    testWidgets('with a change back asks and stays', (tester) async {
      await openEditor(tester, hasUnsavedChanges: true);

      await goBack(tester);

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
      expect(find.byKey(editor), findsOneWidget);
    });

    testWidgets('keeping on editing leaves the editor open', (tester) async {
      await openEditor(tester, hasUnsavedChanges: true);
      await goBack(tester);

      await tester.tapKey(ConfirmationDialogKeys.cancelButton);

      expect(find.byKey(editor), findsOneWidget);
    });

    testWidgets('leaving the changes closes the editor', (tester) async {
      await openEditor(tester, hasUnsavedChanges: true);
      await goBack(tester);

      await tester.tapKey(ConfirmationDialogKeys.confirmButton);

      expect(find.byKey(editor), findsNothing);
    });

    testWidgets('two backs at once ask once', (tester) async {
      await openEditor(tester, hasUnsavedChanges: true);

      Navigator.of(tester.element(find.byKey(editor)))
        ..maybePop()
        ..maybePop();
      await tester.pumpAndSettle();
      await tester.tapKey(ConfirmationDialogKeys.cancelButton);

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
      expect(find.byKey(editor), findsOneWidget);
    });

    testWidgets('the answer to the question is tracked', (tester) async {
      await openEditor(tester, hasUnsavedChanges: true);
      await goBack(tester);

      await tester.tapKey(ConfirmationDialogKeys.confirmButton);

      expect(
        analytics.trackedEventsOf<RuleChangesPromptAnswer>().map(
          (event) => event.isDiscarded,
        ),
        [true],
      );
    });

    testWidgets('keeping on editing is tracked too', (tester) async {
      await openEditor(tester, hasUnsavedChanges: true);
      await goBack(tester);

      await tester.tapKey(ConfirmationDialogKeys.cancelButton);

      expect(
        analytics.trackedEventsOf<RuleChangesPromptAnswer>().map(
          (event) => event.isDiscarded,
        ),
        [false],
      );
    });

    testWidgets('the result of leaving reaches whoever opened the editor', (
      tester,
    ) async {
      await openEditor(tester, hasUnsavedChanges: true);
      Navigator.of(tester.element(find.byKey(editor))).maybePop('left');
      await tester.pumpAndSettle();

      await tester.tapKey(ConfirmationDialogKeys.confirmButton);

      expect(await results.single, 'left');
    });

    testWidgets('leaving a save that has since failed asks about the changes', (
      tester,
    ) async {
      final isSaving = ValueNotifier(true);
      addTearDown(isSaving.dispose);
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: ValueListenableBuilder<bool>(
              valueListenable: isSaving,
              builder: (context, saving, _) => UnsavedChangesGuard(
                hasUnsavedChanges: true,
                isSaving: saving,
                words: LeavingWords.ruleEditor(isSaving: saving),
                child: const Scaffold(key: editor),
              ),
            ),
          ),
        ),
      );
      await goBack(tester);
      isSaving.value = false;
      await tester.pump();

      await tester.tapKey(ConfirmationDialogKeys.confirmButton);

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
      expect(find.byKey(editor), findsOneWidget);
    });

    testWidgets('back during a save asks even with nothing changed', (
      tester,
    ) async {
      await openEditor(tester, hasUnsavedChanges: false, isSaving: true);

      await goBack(tester);

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
      expect(find.byKey(editor), findsOneWidget);
    });

    testWidgets('leaving during a save is not offered as destroying anything', (
      tester,
    ) async {
      await openEditor(tester, hasUnsavedChanges: true, isSaving: true);
      await goBack(tester);

      expect(
        tester
            .widget<ConfirmationDialog>(find.byType(ConfirmationDialog))
            .isDestructive,
        isFalse,
      );
    });

    testWidgets('a save left from another screen destroys nothing either', (
      tester,
    ) async {
      await openEditor(
        tester,
        hasUnsavedChanges: true,
        isSaving: true,
        words: const LeavingWords(
          title: 'الإجابة بتتحفظ',
          explanation: 'لو خرجت دلوقتي مش هتعرف اتحفظت ولا لأ.',
          confirmLabel: 'اخرج',
          cancelLabel: 'استنى',
        ),
      );
      await goBack(tester);

      expect(
        tester
            .widget<ConfirmationDialog>(find.byType(ConfirmationDialog))
            .isDestructive,
        isFalse,
      );
    });

    testWidgets('leaving during a save is not tracked as a discard', (
      tester,
    ) async {
      await openEditor(tester, hasUnsavedChanges: true, isSaving: true);
      await goBack(tester);

      await tester.tapKey(ConfirmationDialogKeys.confirmButton);

      expect(find.byKey(editor), findsNothing);
      expect(analytics.trackedEventsOf<RuleChangesPromptAnswer>(), isEmpty);
    });
  });
}
