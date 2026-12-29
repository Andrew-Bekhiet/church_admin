import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_draft_words.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 10);
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const service = CoreCohort(
    id: 'service-1',
    ref: 'svc:service-1',
    name: 'ابتدائي',
    kind: CoreCohortKind.service,
    deleted: false,
  );

  EditedGroupRuleDraft editReaching(
    int reaches, {
    List<GroupAudience> audiences = const [
      GroupAudience.members,
      GroupAudience.servants,
    ],
  }) => EditedGroupRuleDraft.of(
    GroupRule(
      id: 'rule-1',
      cohortId: 'cohort-1',
      cohortName: 'فصل رابعة',
      audiences: audiences,
      mode: GroupRuleMode.add,
      startsOn: '2026-12-01',
      canEdit: true,
      reaches: reaches,
      current: const GroupRuleVersion(
        effectiveDate: '2026-12-01',
        weekdays: [],
      ),
    ),
    today: today,
    programItems: const [],
  );

  NewGroupRuleDraft newDraft() => NewGroupRuleDraft.forCohort(
    classCohort,
    today: today,
    programItems: const [],
  );

  setUpAll(() => initializeDateFormatting('ar_EG'));

  group('GroupRuleDraftWords.reachInWords', () {
    for (final (reaches, words) in [
      (0, 'هيوصل للمخدومين والخدام'),
      (1, 'هيوصل لـ ١ مخدوم وخادم'),
      (2, 'هيوصل لـ ٢ مخدومين وخدام'),
      (3, 'هيوصل لـ ٣ مخدومين وخدام'),
      (11, 'هيوصل لـ ١١ مخدوم وخادم'),
    ]) {
      test('a mixed audience of $reaches reads «$words»', () {
        expect(editReaching(reaches).reachInWords(classCohort), words);
      });
    }

    for (final (audience, words) in [
      (GroupAudience.members, 'هيوصل لـ ٣ مخدومين'),
      (GroupAudience.servants, 'هيوصل لـ ٣ خدام'),
    ]) {
      test('3 of the ${audience.name} are named as such', () {
        expect(
          editReaching(3, audiences: [audience]).reachInWords(classCohort),
          words,
        );
      });
    }

    test('2 servants take the dual', () {
      expect(
        editReaching(
          2,
          audiences: [GroupAudience.servants],
        ).reachInWords(classCohort),
        'هيوصل لخادمين اتنين',
      );
    });

    for (final (cohort, words) in [
      (classCohort, 'هيوصل للفصل كله'),
      (service, 'هيوصل للخدمة كلها'),
    ]) {
      test('a new rule of a ${cohort.kind.name} reaches it whole', () {
        expect(newDraft().reachInWords(cohort), words);
      });
    }

    test('a new rule for servants only reaches all of them', () {
      expect(
        newDraft()
            .copyWith(audiences: [GroupAudience.servants])
            .reachInWords(service),
        'هيوصل لكل الخدام',
      );
    });
  });

  group('GroupRuleDraftWords', () {
    test('the kind is followed by who it is for', () {
      expect(
        editReaching(3).kindAndAudiencesInWords,
        'زوّد بنود، المخدومين والخدام',
      );
    });

    for (final (start, end, words) in [
      (today, null, 'من النهارده، مفتوح'),
      (today.plusDays(1), null, 'من بكرة، مفتوح'),
      (today.plusDays(5), null, 'من ١٥ ديسمبر، مفتوح'),
      (today, today.plusDays(27), 'من النهارده لحد ٦ يناير ٢٠٢٧'),
      (
        today,
        const CairoDay(year: 2028, month: 12, day: 10),
        'من النهارده لحد ١٠ ديسمبر ٢٠٢٨',
      ),
    ]) {
      test('the dates read «$words»', () {
        expect(
          newDraft().copyWith(startsOn: start, endsOn: () => end).datesInWords,
          words,
        );
      });
    }
  });
}
