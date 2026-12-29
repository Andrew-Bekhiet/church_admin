import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_split_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/split_verses_outcome.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/group_rule_editor_screen_harness.dart';
import '../../support/member_rule_screen_harness.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 27, 10));
  const itemKey = 'v_0a0b0c0d';
  const lastDay = CairoDay(year: 2027, month: 1, day: 3);
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const passage = DatedPassage(
    date: '2027-01-06',
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    fromVerse: 1,
    toVerse: 4,
  );

  setUpAll(() => initializeDateFormatting('ar_EG'));
  tearDown(defaultTearDown);

  testWidgets('a start of another year is said with it when the verses are '
      'recounted', (tester) async {
    await withClock(noon, () async {
      await SpiritualNotebookTestApp.pump(
        tester,
        SplitVersesOutcome(
          state: const VerseSplitNotAsked(),
          onRetry: () {},
          recountedFrom: const CairoDay(year: 2025, month: 12, day: 14),
        ),
      );
    });

    expect(
      tester.textOf(RuleVersesSheetKeys.recounted),
      'الآيات هتتعد من تاني من يوم ١٤ ديسمبر ٢٠٢٥ بالعدد والأيام دول.',
    );
  });

  group('a class rule whose last day is moved', () {
    late GroupRuleEditorScreenHarness harness;

    setUp(() => harness = GroupRuleEditorScreenHarness());

    Future<GroupRuleEditorCubit> openEditor(
      WidgetTester tester,
      Json verses,
    ) async {
      await harness.pumpEditor(
        tester,
        cohort: classCohort,
        offered: const [],
        features: const {CoreFeature.ruleVerses},
        rule: GroupRule.fromJson({
          'id': 'rule-1',
          'cohort_id': 'cohort-1',
          'cohort_name': 'فصل رابعة',
          'audiences': ['members'],
          'mode': 'add',
          'starts_on': '2026-12-01',
          'ends_on': null,
          'can_edit': true,
          'reaches': 28,
          'current': {
            'effective_date': '2026-12-01',
            'weekdays': [
              {
                'weekday': 3,
                'items': [
                  {
                    'key': itemKey,
                    'type': 'check',
                    'target': 1,
                    'core': false,
                    'verses': verses,
                  },
                ],
              },
            ],
          },
          'next': null,
        }),
      );

      return tester
          .element(find.byKey(GroupRuleEditorScreenKeys.content))
          .read<GroupRuleEditorCubit>();
    }

    testWidgets('before a date says so by the verses and sends nothing', (
      tester,
    ) async {
      await withClock(noon, () async {
        final cubit = await openEditor(tester, {
          'mode': 'by_day',
          'days': [
            {...passage.toWriteJson(), 'book_name': 'إنجيل متى'},
          ],
          'remind_at': null,
        });
        cubit.chooseEnd(lastDay);
        await tester.pumpAndSettle();

        await tester.tapKey(RuleSaveBarKeys.save);
      });

      expect(
        tester.textOf(GroupRuleEditorViewKeys.itemsProblem),
        'إنجيل متى ٥: يوم ٦ يناير ٢٠٢٧ بعد آخر يوم في القانون. '
        'غيّر تاريخه أو شيله، أو غيّر آخر يوم.',
      );
      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
    });

    testWidgets('before a split is done says so on its tile', (tester) async {
      await withClock(noon, () async {
        final cubit = await openEditor(tester, {
          'mode': 'split',
          'book': 'MAT',
          'book_name': 'إنجيل متى',
          'chapter': 5,
          'per_day': 4,
          'start_date': '2026-12-13',
          'remind_at': null,
          'last_day': '2027-03-03',
        });
        cubit.chooseEnd(lastDay);
        await tester.pumpAndSettle();
      });

      expect(
        tester.textOf(RuleEntryTileKeys.versesFor(itemKey)),
        '٤ آيات في اليوم، القانون هيخلص يوم ٣ يناير ٢٠٢٧، '
        'قبل ما الإصحاح يخلص',
      );
    });
  });

  testWidgets("a member's rule whose first day moves past a new date says so "
      'by the verses and sends nothing', (tester) async {
    final harness = MemberRuleScreenHarness(
      person: const ResolvedPersonInfo(
        personRef: 'person-1',
        displayName: 'ماركو مينا',
      ),
      cohort: classCohort,
      permissions: const {
        UserPermission.approved,
        UserPermission.readAllData,
        UserPermission.writeAllData,
      },
    );
    harness.server.reply(harness.rulePath, [
      const FakeCoreReply(200, {
        'source': 'personal',
        'offered_items': <Object>[],
        'weekdays': <Object>[],
      }),
    ]);

    await withClock(noon, () async {
      await harness.pumpScreen(
        tester,
        groupRulesOn: true,
        features: const {CoreFeature.ruleVerses},
      );
      tester
          .element(find.byKey(ServantMemberRuleScreenKeys.content))
          .read<ServantMemberRuleCubit>()
        ..addItem(
          const NewVersesItem(
            DatedVerses(days: [passage]),
            chosenDays: {CoreWeekday.wednesday},
          ),
        )
        ..chooseStart(const CairoDay(year: 2027, month: 1, day: 10));
      await tester.pumpAndSettle();

      await tester.tapKey(RuleSaveBarKeys.save);
      await tester.pumpAndSettle();
    });

    expect(
      tester.textOf(ServantMemberRuleScreenKeys.versesOutsideDates),
      'إنجيل متى ٥: يوم ٦ يناير ٢٠٢٧ قبل اليوم اللي التعديل بيبدأ منه. '
      'غيّر تاريخه أو شيله، أو غيّر يوم البداية.',
    );
    expect(
      harness.server
          .requestsTo(harness.rulePath)
          .where((request) => request.method == 'PUT'),
      isEmpty,
    );
  });
}
