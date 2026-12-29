import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_own_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  // The service he serves in, which the app holds.
  const service = CoreCohort(
    id: 'service-1',
    ref: 'svc:service-1',
    name: 'ثانوي',
    kind: CoreCohortKind.service,
    deleted: false,
  );
  const profile = ServantNotebookCubitFixture.profile;
  const effectiveDate = '2026-11-21';
  const upcomingDate = '2026-12-14';
  const rule = RuleView(
    source: RuleSource.program,
    setByKind: 'program',
    effectiveDate: effectiveDate,
    weekdays: [],
    offeredItems: [],
    upcoming: RuleView(
      source: RuleSource.personal,
      setByKind: 'servant',
      effectiveDate: upcomingDate,
      weekdays: [],
      offeredItems: [],
    ),
  );

  late MockCoreNotebookApi notebookApi;

  setUp(() {
    notebookApi = MockCoreNotebookApi();
    when(() => notebookApi.getRule(profile.id)).thenAnswer((_) async => rule);
    final bootstrap = MockSpiritualNotebookBootstrapCubit();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [service],
        selectedCohort: service,
      ),
    );
    initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
    ]);
  });

  tearDown(resetGlobalProviderContainer);

  Future<void> pumpScreen(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      ServantOwnRuleScreen(
        profileId: profile.id,
        displayName: profile.displayName,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('ServantOwnRuleScreen', () {
    testWidgets('his rule holds its place while it is read', (tester) async {
      when(
        () => notebookApi.getRule(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantOwnRuleScreen(
          profileId: profile.id,
          displayName: profile.displayName,
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(ServantOwnRuleScreenKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('his rule says from which day it applies, left to right', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(
        tester.widget<Text>(find.byKey(ServantRuleHeaderKeys.setBy)).data,
        endsWith('من يوم: ${effectiveDate.leftToRightDate}'),
      );
    });

    testWidgets('his next rule says from which day it starts, left to right', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: find.byKey(ServantRuleHeaderKeys.upcomingBanner),
                matching: find.byType(Text),
              ),
            )
            .data,
        'قانون جديد يبدأ من ${upcomingDate.leftToRightDate}',
      );
    });

    group('what he added himself', () {
      const ownSource = {'kind': 'own'};
      const itemKey = 'c_0a1b2c3d';
      const questionKey = 'q_44444444';

      setUp(() {
        when(() => notebookApi.getRule(profile.id)).thenAnswer(
          (_) async => RuleView.fromJson(const {
            'source': 'personal',
            'weekdays': [
              {
                'weekday': 0,
                'items': [
                  {
                    'key': itemKey,
                    'title': 'زيارة مريض',
                    'type': 'check',
                    'target': 1,
                    'source': ownSource,
                  },
                  {
                    'key': questionKey,
                    'type': 'check',
                    'target': 1,
                    'title': 'اتعلمت إيه؟',
                    'question': {
                      'text': 'اتعلمت إيه؟',
                      'answer_kind': 'text',
                      'visibility': 'private',
                      'counts_in_points': false,
                    },
                    'source': ownSource,
                  },
                ],
              },
            ],
          }),
        );
      });

      testWidgets('is tagged in words said to him', (tester) async {
        await pumpScreen(tester);

        expect(
          tester
              .widget<RuleTag>(find.byKey(RuleEntryTileKeys.tagFor(itemKey)))
              .label,
          'ضفته لنفسك',
        );
        expect(
          tester
              .widgetList<RuleTag>(
                find.descendant(
                  of: find.byKey(RuleQuestionCardKeys.selfFor(questionKey)),
                  matching: find.byType(RuleTag),
                ),
              )
              .map((tag) => tag.label),
          contains('ضفته لنفسك'),
        );
      });
    });

    group('an item a service rule adds', () {
      final priestSource = ItemSource(
        kind: RuleSource.cohort,
        cohortId: service.id,
        cohortName: service.name,
        ruleId: 'rule-1',
        setByName: 'أبونا يوحنا',
      );
      final reading = RuleItem(
        key: 'r_0000abcd',
        type: CoreItemType.count,
        target: 2,
        core: false,
        reading: const ReadingSpec(
          book: 'ACT',
          bookName: 'أعمال الرسل',
          fromChapter: 1,
          toChapter: 28,
        ),
        source: priestSource,
      );
      // The service's rule is his whole rule.
      final withReading = RuleView(
        source: RuleSource.program,
        setByKind: 'program',
        fullRuleSource: priestSource,
        offeredItems: const [],
        weekdays: [
          RuleWeekday(weekday: 0, items: [reading]),
        ],
      );

      setUp(() {
        when(
          () => notebookApi.getRule(profile.id),
        ).thenAnswer((_) async => withReading);
      });

      testWidgets('is called by its book', (tester) async {
        await pumpScreen(tester);

        expect(
          tester
              .widget<Text>(
                find.byKey(RuleEntryTileKeys.nameFor(reading.key)),
              )
              .data,
          reading.nameIn(t),
        );
      });

      testWidgets('his rule says the service rule is his whole rule', (
        tester,
      ) async {
        await pumpScreen(tester);

        expect(
          tester
              .widget<RuleTag>(find.byKey(ServantRuleHeaderKeys.sourceTag))
              .label,
          'من قانون خدمة ${service.name}',
        );
      });

      testWidgets('says where it comes from and who set it', (tester) async {
        await pumpScreen(tester);

        expect(
          tester
              .widget<RuleTag>(
                find.byKey(RuleEntryTileKeys.tagFor(reading.key)),
              )
              .label,
          'من قانون الخدمة',
        );
        expect(
          tester.widget<Text>(find.byKey(ServantRuleHeaderKeys.heading)).data,
          'قانونك من أبونا يوحنا',
        );
      });
    });
  });
}
