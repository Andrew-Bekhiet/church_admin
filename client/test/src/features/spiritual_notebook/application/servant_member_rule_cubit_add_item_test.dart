import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

class MockUuid extends Mock implements Uuid {}

void main() {
  final followUpOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
  );

  group('ServantMemberRuleCubit', () {
    late MockCoreSupervisionApi supervisionApi;
    late MockCoreGroupRulesApi groupRulesApi;

    const classCohort = CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      parentRef: 'svc:service-1',
      deleted: false,
    );
    const ruleSetter = CoreUserRole(
      isPriest: false,
      churchWide: {},
      byCohortRef: {
        'svc:service-1': {
          CoreServantPermission.view,
          CoreServantPermission.setRule,
        },
      },
    );
    const prayer = RuleItem(
      key: 'prayer_prime',
      type: CoreItemType.check,
      target: 1,
      core: true,
    );
    const programRule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      weekdays: [
        RuleWeekday(weekday: 0, items: [prayer]),
      ],
      offeredItems: [prayer],
    );
    const loaded = ServantMemberRuleLoaded(
      rule: programRule,
      level: 1,
      part: 2,
      canSetRule: true,
    );

    setUpAll(() => registerFallbackValue(<RuleWeekday>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      groupRulesApi = MockCoreGroupRulesApi();
      when(
        () => supervisionApi.getPersonRule('person-1'),
      ).thenAnswer((_) async => programRule);
    });

    group('«+ بند» on his own rule', () {
      final customKey = RegExp(r'^c_[0-9a-f]{8}$');
      const praying = NewCustomItem(
        title: 'صلاة للفصل',
        type: CoreItemType.count,
        target: 3,
      );
      const acts = BibleBook(
        code: 'ACT',
        name: 'أعمال الرسل',
        chapters: 28,
        testament: BibleTestament.newTestament,
      );
      const effectiveDate = CairoDay(year: 2026, month: 12, day: 8);
      List<RuleWeekday>? sentWeekdays;

      ServantMemberRuleCubit buildCubit({Uuid uuid = const Uuid()}) =>
          ServantMemberRuleCubit(
            supervisionApi: supervisionApi,
            groupRulesApi: groupRulesApi,
            featureFlags: followUpOn,
            personRef: 'person-1',
            role: ruleSetter,
            cohort: classCohort,
            uuid: uuid,
          );

      void answerSave() {
        when(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            effectiveDate: any(named: 'effectiveDate'),
            weekdays: any(named: 'weekdays'),
          ),
        ).thenAnswer((invocation) async {
          sentWeekdays =
              invocation.namedArguments[#weekdays] as List<RuleWeekday>;

          return programRule;
        });
      }

      setUp(() => sentWeekdays = null);

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'a free item is listed with a key of its own',
        build: buildCubit,
        seed: () => loaded,
        act: (cubit) => cubit.addItem(praying),
        verify: (cubit) => expect(
          (cubit.state as ServantMemberRuleLoaded).addedItems.single,
          isA<RuleItem>()
              .having((item) => item.key, 'key', matches(customKey))
              .having((item) => item.title, 'title', praying.title),
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'two free items that draw the same key both stay, each with its own',
        build: () {
          final uuid = MockUuid();
          final drawn = [
            'aaaaaaaa-0000-4000-8000-000000000000',
            'aaaaaaaa-0000-4000-8000-000000000000',
            'bbbbbbbb-0000-4000-8000-000000000000',
          ].iterator;
          when(uuid.v4).thenAnswer((_) {
            drawn.moveNext();

            return drawn.current;
          });

          return buildCubit(uuid: uuid);
        },
        seed: () => loaded,
        act: (cubit) => cubit
          ..addItem(praying)
          ..addItem(praying),
        verify: (cubit) => expect(
          {
            for (final item
                in (cubit.state as ServantMemberRuleLoaded).addedItems)
              item.key,
          },
          hasLength(2),
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'the books a reading picks from are read',
        build: () {
          when(groupRulesApi.getBibleBooks).thenAnswer((_) async => [acts]);

          return buildCubit();
        },
        seed: () => loaded,
        act: (cubit) => cubit.loadBooks(),
        verify: (cubit) => expect(
          (cubit.state as ServantMemberRuleLoaded).books,
          [acts],
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'a new reading is sent counting its chapters from the day the rule '
        'starts',
        build: () {
          answerSave();

          return buildCubit();
        },
        seed: () => loaded,
        act: (cubit) {
          const reading = NewReadingItem(
            book: acts,
            fromChapter: 1,
            toChapter: 28,
            chaptersPerDay: 1,
          );
          final item = reading.toRuleItem(newKeyHex: () => '0000abcd');

          return cubit.saveRule(
            effectiveDate: effectiveDate,
            weekdays: [
              RuleWeekday(weekday: 0, items: [item]),
            ],
          );
        },
        verify: (_) => expect(
          sentWeekdays?.single.items.single.reading?.startDate,
          effectiveDate.wire,
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'a free item goes to the Core with its title',
        build: () {
          answerSave();

          return buildCubit();
        },
        seed: () => loaded,
        act: (cubit) => cubit.saveRule(
          effectiveDate: effectiveDate,
          weekdays: [
            RuleWeekday(
              weekday: 0,
              items: [praying.toRuleItem(newKeyHex: () => '0000abcd')],
            ),
          ],
        ),
        verify: (_) => expect(
          sentWeekdays?.single.toWriteJson()['items'],
          [
            {
              'key': 'c_0000abcd',
              'target': praying.target,
              'custom': {
                'title': praying.title,
                'type': praying.type.wireName,
              },
            },
          ],
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'what «+ بند» added is cleared once the rule is saved',
        build: () {
          answerSave();

          return buildCubit();
        },
        seed: () => loaded,
        act: (cubit) async {
          cubit.addItem(praying);
          await cubit.saveRule(effectiveDate: effectiveDate, weekdays: []);
        },
        verify: (cubit) => expect(
          (cubit.state as ServantMemberRuleLoaded).addedItems,
          isEmpty,
        ),
      );
    });
  });
}
