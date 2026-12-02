import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('ServantRuleCubit', () {
    late _MockCoreSupervisionApi supervisionApi;

    const prayerItem = RuleItem(
      key: 'morning_prayer',
      type: 'check',
      target: 1,
      core: true,
    );
    const weekdays = [
      RuleWeekday(weekday: 1, items: [prayerItem]),
    ];
    const initialRule = RuleView(
      source: 'program',
      setByKind: 'program',
      weekdays: weekdays,
      offeredItems: [prayerItem],
    );
    const updatedRule = RuleView(
      source: 'servant',
      setByKind: 'servant',
      setByName: 'أستاذ مينا',
      effectiveDate: '2026-12-08',
      weekdays: weekdays,
      offeredItems: [prayerItem],
    );
    const levelUpdateResult = LevelUpdateResult(
      level: 2,
      part: 1,
      levelSince: '2026-12-07',
      completeDays: 0,
      daysNeeded: 120,
    );
    const serverError = CoreServerException(
      code: 'internal',
      message: 'raw error',
      statusCode: 500,
    );

    setUp(() {
      supervisionApi = _MockCoreSupervisionApi();
    });

    blocTest<ServantRuleCubit, ServantRuleState>(
      'loading a person rule populates the rule in state',
      build: () {
        when(
          () => supervisionApi.getPersonRule('person-1'),
        ).thenAnswer((_) async => initialRule);

        return ServantRuleCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.loadRule('person-1'),
      expect: () => const [
        ServantRuleState(isLoading: true),
        ServantRuleState(rule: initialRule),
      ],
    );

    blocTest<ServantRuleCubit, ServantRuleState>(
      'loading a person rule emits a sanitized error message on failure',
      build: () {
        when(
          () => supervisionApi.getPersonRule('person-1'),
        ).thenThrow(serverError);

        return ServantRuleCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.loadRule('person-1'),
      expect: () => [
        const ServantRuleState(isLoading: true),
        ServantRuleState(errorMessage: serverError.userMessage),
      ],
    );

    blocTest<ServantRuleCubit, ServantRuleState>(
      'saving a rule updates state with the returned rule and returns null',
      build: () {
        when(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            effectiveDate: '2026-12-08',
            weekdays: weekdays,
          ),
        ).thenAnswer((_) async => updatedRule);

        return ServantRuleCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantRuleState(rule: initialRule),
      act: (cubit) async {
        final error = await cubit.saveRule(
          personRef: 'person-1',
          effectiveDate: '2026-12-08',
          weekdays: weekdays,
        );
        expect(error, isNull);
      },
      expect: () => const [
        ServantRuleState(isSaving: true, rule: initialRule),
        ServantRuleState(rule: updatedRule),
      ],
    );

    blocTest<ServantRuleCubit, ServantRuleState>(
      'saving a rule disables editing when forbidden',
      build: () {
        when(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            effectiveDate: '2026-12-08',
            weekdays: weekdays,
          ),
        ).thenThrow(const CoreForbiddenException(message: 'forbidden'));

        return ServantRuleCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) async {
        final error = await cubit.saveRule(
          personRef: 'person-1',
          effectiveDate: '2026-12-08',
          weekdays: weekdays,
        );
        expect(error, 'ليست لديك صلاحية تعديل القانون');
      },
      expect: () => const [
        ServantRuleState(isSaving: true),
        ServantRuleState(canEdit: false),
      ],
    );

    blocTest<ServantRuleCubit, ServantRuleState>(
      'updating a person level clears saving state and returns null on success',
      build: () {
        when(
          () => supervisionApi.setPersonLevel(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            level: 2,
            part: 1,
          ),
        ).thenAnswer((_) async => levelUpdateResult);

        return ServantRuleCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) async {
        final error = await cubit.updateLevel(
          personRef: 'person-1',
          level: 2,
          part: 1,
        );
        expect(error, isNull);
      },
      expect: () => const [
        ServantRuleState(isSaving: true),
        ServantRuleState(),
      ],
    );

    blocTest<ServantRuleCubit, ServantRuleState>(
      'updating a person level disables editing when forbidden',
      build: () {
        when(
          () => supervisionApi.setPersonLevel(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            level: 2,
            part: 1,
          ),
        ).thenThrow(const CoreForbiddenException(message: 'forbidden'));

        return ServantRuleCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) async {
        final error = await cubit.updateLevel(
          personRef: 'person-1',
          level: 2,
          part: 1,
        );
        expect(error, 'ليست لديك صلاحية تعديل المستوى');
      },
      expect: () => const [
        ServantRuleState(isSaving: true),
        ServantRuleState(canEdit: false),
      ],
    );
  });
}
