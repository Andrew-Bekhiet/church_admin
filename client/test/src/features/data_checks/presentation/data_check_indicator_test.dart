import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/data_checks_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_detail.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_group.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_override.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_rule.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_detail_row.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_emblem.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_indicator.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_override_selector.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_report_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../material_ui_test_app.dart';
import '../../../test_provider_scope.dart';
import '../../../utils.dart';

void main() {
  group('DataCheckIndicator', () {
    const passedDetail = DataCheckDetail(
      group: DataCheckGroup.family,
      check: DataCheckRule.hasFamilyAdmin,
      passed: true,
    );
    const failedDetail = DataCheckDetail(
      group: DataCheckGroup.address,
      check: DataCheckRule.hasStreet,
      passed: false,
    );
    const details = [passedDetail, failedDetail];
    final incomplete = DataCheck(
      familyId: 'family',
      completenessPercent: 37,
      checksDetails: details,
    );
    final complete = DataCheck(
      familyId: 'family',
      isComplete: true,
      familyCheck: true,
      addressCheck: true,
      checksDetails: details,
    );

    late _MockDataChecksDAO dao;

    setUp(() {
      dao = _MockDataChecksDAO();
      final database = _MockDatabaseService();
      when(() => database.dataChecks).thenReturn(dao);
      initGlobalProviderContainer([
        databaseServiceProvider.overrideWithValue(database),
      ]);
    });
    tearDown(defaultTearDown);

    Future<void> pumpIndicator(
      WidgetTester tester,
      DataCheck dataCheck, {
      bool canChangeDataCheck = true,
    }) => tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: DataCheckIndicator(
                dataCheck: dataCheck,
                canChangeDataCheck: canChangeDataCheck,
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('a complete family shows the badge, not a progress ring', (
      tester,
    ) async {
      await pumpIndicator(tester, complete);

      expect(find.byKey(DataCheckEmblemKeys.completeBadge), findsOneWidget);
      expect(find.byKey(DataCheckEmblemKeys.progressRing), findsNothing);
    });

    testWidgets('an incomplete family shows how far it is from complete', (
      tester,
    ) async {
      await pumpIndicator(tester, incomplete);

      final ring = tester.widget<CircularProgressIndicator>(
        find.byKey(DataCheckEmblemKeys.progressRing),
      );
      expect(ring.value, incomplete.completenessPercent / 100);
      expect(find.byKey(DataCheckEmblemKeys.completeBadge), findsNothing);
    });

    testWidgets(
      'tapping the indicator opens a report that marks each check passed or failed',
      (tester) async {
        await pumpIndicator(tester, incomplete);

        await tester.tap(find.byType(DataCheckIndicator));
        await tester.pumpAndSettle();

        Finder iconIn(DataCheckDetail detail) => find.descendant(
          of: find.byKey(DataCheckDetailRowKeys.selfFor(detail)),
          matching: find.byType(Icon),
        );
        expect(
          tester.widget<Icon>(iconIn(passedDetail)).icon,
          Symbols.check_circle,
        );
        expect(tester.widget<Icon>(iconIn(failedDetail)).icon, Symbols.cancel);
      },
    );

    testWidgets(
      'check results are announced to screen readers as passed or failed',
      (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          MaterialUiTestApp.withThemeAndLocale(
            child: Scaffold(
              body: Column(
                children: [
                  DataCheckDetailRow(detail: passedDetail),
                  DataCheckDetailRow(detail: failedDetail),
                ],
              ),
            ),
          ),
        );

        Finder labelIn(DataCheckDetail detail, String label) => find.descendant(
          of: find.byKey(DataCheckDetailRowKeys.selfFor(detail)),
          matching: find.bySemanticsLabel(label),
        );
        expect(labelIn(passedDetail, 'اجتاز الفحص'), findsOneWidget);
        expect(labelIn(failedDetail, 'لم يجتز الفحص'), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets(
      'a user who cannot change the data check sees the report without the override controls',
      (tester) async {
        await pumpIndicator(tester, incomplete, canChangeDataCheck: false);

        await tester.tap(find.byType(DataCheckIndicator));
        await tester.pumpAndSettle();

        expect(
          find.byKey(DataCheckDetailRowKeys.selfFor(failedDetail)),
          findsOneWidget,
        );
        expect(find.byType(SegmentedButton<DataCheckOverride>), findsNothing);
      },
    );

    testWidgets('the report stays open while an override is saving', (
      tester,
    ) async {
      final save = Completer<bool>();
      when(
        () => dao.tryOverride(familyId: incomplete.familyId, isComplete: true),
      ).thenAnswer((_) => save.future);
      await pumpIndicator(tester, incomplete);
      await tester.tap(find.byType(DataCheckIndicator));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(
          DataCheckOverrideSelectorKeys.segmentFor(
            DataCheckOverride.markedComplete,
          ),
        ),
      );
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(DataCheckReportDialog), findsOneWidget);

      save.complete(true);
      await tester.pumpAndSettle();
    });
  });
}

class _MockDatabaseService extends Mock implements DatabaseService {}

class _MockDataChecksDAO extends Mock implements DataChecksDAO {}
