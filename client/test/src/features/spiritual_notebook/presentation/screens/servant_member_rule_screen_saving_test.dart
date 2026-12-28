import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

/// Saving a member's level and rule: the day a level starts reads left to
/// right, and what «+ بند» adds is sent while what his class adds is not.
void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const person = ResolvedPersonInfo(
    personRef: 'person-1',
    displayName: 'ماركو مينا',
  );
  const effectiveDate = '2026-11-21';
  const levelSince = '2026-12-09';
  const ownPrayerKey = 'prayer_prime';
  const classReadingKey = 'r_0000abcd';
  final rulePath = '/v1/people/${person.personRef}/rule';

  late FakeCoreServer server;

  Future<void> pumpScreen(
    WidgetTester tester, {
    bool groupRulesOn = false,
    int? level,
    int? part,
    bool disableAnimations = false,
  }) async {
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(
      User(
        uid: 'servant-1',
        name: 'خادم',
        person: Person(id: 'servant-person-1', name: 'مينا عادل'),
        permissions: const PermissionsSet.fromSet({
          UserPermission.approved,
          UserPermission.readAllData,
          UserPermission.writeAllData,
        }),
      ),
    );
    final bootstrap = MockSpiritualNotebookBootstrapCubit();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [classCohort],
        selectedCohort: classCohort,
      ),
    );
    initGlobalProviderContainer([
      coreSupervisionApiProvider.overrideWithValue(
        CoreSupervisionApi(http: server.httpClient),
      ),
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      authBlocProvider.overrideWithValue(authBloc),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
          enableSpiritualNotebookGroupRules: groupRulesOn,
        ),
      ),
    ]);
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await SpiritualNotebookTestApp.pump(
      tester,
      ServantMemberRuleScreen(
        person: person,
        cohort: classCohort,
        level: level,
        part: part,
      ),
      disableAnimations: disableAnimations,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  /// The body of the one rule the screen saved.
  Object? sentRule() => server
      .requestsTo(rulePath)
      .where((request) => request.method == 'PUT')
      .single
      .data;

  setUp(() => server = FakeCoreServer());

  tearDown(defaultTearDown);

  group('ServantMemberRuleScreen', () {
    testWidgets('his rule holds its place while it is read', (tester) async {
      server.reply(rulePath, [Completer<FakeCoreReply>().future]);

      await pumpScreen(tester, disableAnimations: true);

      expect(find.byKey(ServantMemberRuleScreenKeys.loading), findsOneWidget);
    });

    testWidgets('a saved level says from which day it starts, left to right', (
      tester,
    ) async {
      server
        ..reply(rulePath, [
          const FakeCoreReply(200, {
            'source': 'personal',
            'effective_date': effectiveDate,
          }),
        ])
        ..reply('/v1/people/${person.personRef}/level', [
          const FakeCoreReply(200, {
            'level': 1,
            'part': 1,
            'level_since': levelSince,
          }),
        ]);
      await pumpScreen(tester, level: 1, part: 1);
      await tapKey(tester, ServantMemberRuleScreenKeys.levelButton);
      await tapKey(tester, ServantLevelDialogKeys.saveButton);

      expect(
        tester
            .widget<Text>(find.byKey(ServantMemberRuleScreenKeys.outcome))
            .data,
        'تم تحديث المستوى ويبدأ من ${levelSince.leftToRightDate}',
      );
    });

    testWidgets('saving his rule keeps out what his class adds on top', (
      tester,
    ) async {
      server.reply(rulePath, [
        FakeCoreReply(200, {
          'source': 'personal',
          'effective_date': effectiveDate,
          'full_rule_source': {'kind': 'personal'},
          'offered_items': [
            {'key': ownPrayerKey, 'type': 'check', 'target': 1},
          ],
          'weekdays': [
            {
              'weekday': 0,
              'items': [
                {
                  'key': ownPrayerKey,
                  'type': 'check',
                  'target': 1,
                  'source': {'kind': 'personal'},
                },
                {
                  'key': classReadingKey,
                  'type': 'count',
                  'target': 1,
                  'reading': {
                    'book': 'ACT',
                    'from_chapter': 1,
                    'to_chapter': 28,
                    'start_date': effectiveDate,
                  },
                  'source': {
                    'kind': 'cohort',
                    'cohort_id': classCohort.id,
                    'cohort_name': 'رابعة',
                    'rule_id': 'rule-1',
                  },
                },
              ],
            },
          ],
        }),
      ]);
      await pumpScreen(tester);
      await tapKey(tester, ServantRuleEditorKeys.saveButton);

      expect(
        [
          if (sentRule() case {'weekdays': final List<Object?> days})
            for (final day in days)
              if (day case {'items': final List<Object?> items})
                for (final item in items)
                  if (item case {'key': final Object key}) key,
        ],
        [ownPrayerKey],
      );
    });
  });

  group('ServantMemberRuleScreen «+ بند»', () {
    setUp(
      () => server.reply(rulePath, [
        FakeCoreReply(200, {
          'source': 'personal',
          'effective_date': effectiveDate,
          'full_rule_source': {'kind': 'personal'},
          'offered_items': [
            {'key': ownPrayerKey, 'type': 'check', 'target': 1},
          ],
          'weekdays': [
            for (int day = 0; day < 7; day++)
              {
                'weekday': day,
                'items': [
                  {'key': ownPrayerKey, 'type': 'check', 'target': 1},
                ],
              },
          ],
        }),
      ]),
    );

    testWidgets('a free item added with «+ بند» is sent on every day of his '
        'rule', (tester) async {
      const title = 'زيارة';
      await pumpScreen(tester, groupRulesOn: true);
      await tapKey(tester, ServantRuleEditorKeys.addItem);
      await tapKey(
        tester,
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.custom),
      );
      await tester.enterText(find.byKey(CustomItemFormKeys.title), title);
      await tapKey(tester, CustomItemFormKeys.submit);
      await tapKey(tester, ServantRuleEditorKeys.saveButton);

      expect(
        [
          if (sentRule() case {'weekdays': final List<Object?> days})
            for (final day in days)
              if (day case {'items': final List<Object?> items})
                for (final item in items)
                  if (item case {'custom': {'title': final Object title}})
                    title,
        ],
        List.filled(7, title),
      );
    });

    testWidgets('with group rules off his editor offers no «+ بند»', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.byKey(ServantRuleEditorKeys.addItem), findsNothing);
    });
  });
}
