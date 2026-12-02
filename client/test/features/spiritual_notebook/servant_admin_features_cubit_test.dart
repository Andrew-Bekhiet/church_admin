import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('ServantAdminFeaturesCubit', () {
    late _MockCoreSupervisionApi supervisionApi;

    const libraryFeature = AdminFeatureKey(key: 'library', name: 'المكتبة');
    const leaderboardFeature = AdminFeatureKey(
      key: 'leaderboard',
      name: 'لوحة الشرف',
    );
    const churchRow = AdminFeatureRow(
      scope: 'church',
      ref: 'church-1',
      name: 'كنيسة مارمرقس',
      features: {
        'library': AdminFeatureCell(enabled: true, source: 'church'),
        'leaderboard': AdminFeatureCell(enabled: false, source: 'none'),
      },
    );
    const stageRow = AdminFeatureRow(
      scope: 'stage',
      ref: 'stage-prep',
      name: 'مرحلة إعدادي',
      features: {
        'library': AdminFeatureCell(enabled: true, source: 'stage'),
        'leaderboard': AdminFeatureCell(enabled: true, source: 'stage'),
      },
    );
    const serviceRow = AdminFeatureRow(
      scope: 'service',
      ref: 'cohort-1',
      name: 'فصل أولى إعدادي',
      features: {
        'library': AdminFeatureCell(enabled: false, source: 'service'),
        'leaderboard': AdminFeatureCell(enabled: true, source: 'stage'),
      },
    );
    const initialTable = AdminFeatureTable(
      features: [libraryFeature, leaderboardFeature],
      rows: [churchRow, stageRow, serviceRow],
    );
    const updatedTable = AdminFeatureTable(
      features: [libraryFeature, leaderboardFeature],
      rows: [
        AdminFeatureRow(
          scope: 'church',
          ref: 'church-1',
          name: 'كنيسة مارمرقس',
          features: {
            'library': AdminFeatureCell(enabled: false, source: 'church'),
            'leaderboard': AdminFeatureCell(enabled: false, source: 'none'),
          },
        ),
        stageRow,
        serviceRow,
      ],
    );
    const studyYearSetting = AdminSetting(
      key: ServantAdminFeaturesCubit.minIndependentStudyYearKey,
      value: 7,
    );

    setUp(() {
      supervisionApi = _MockCoreSupervisionApi();
    });

    blocTest<ServantAdminFeaturesCubit, ServantAdminFeaturesState>(
      'loads feature table and min independent study year setting',
      build: () {
        when(
          () => supervisionApi.getAdminFeatures(),
        ).thenAnswer((_) async => initialTable);
        when(
          () => supervisionApi.getAdminSetting(
            ServantAdminFeaturesCubit.minIndependentStudyYearKey,
          ),
        ).thenAnswer((_) async => studyYearSetting);

        return ServantAdminFeaturesCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.load(),
      expect: () => const [
        ServantAdminFeaturesState(isLoading: true),
        ServantAdminFeaturesState(
          table: initialTable,
          minIndependentStudyYear: 7,
        ),
      ],
    );

    blocTest<ServantAdminFeaturesCubit, ServantAdminFeaturesState>(
      'marks isForbidden when loading admin features returns 403 forbidden',
      build: () {
        when(() => supervisionApi.getAdminFeatures()).thenThrow(
          const CoreForbiddenException(message: 'Priest only'),
        );
        when(
          () => supervisionApi.getAdminSetting(
            ServantAdminFeaturesCubit.minIndependentStudyYearKey,
          ),
        ).thenAnswer((_) async => studyYearSetting);

        return ServantAdminFeaturesCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.load(),
      expect: () => const [
        ServantAdminFeaturesState(isLoading: true),
        ServantAdminFeaturesState(isForbidden: true),
      ],
    );

    blocTest<ServantAdminFeaturesCubit, ServantAdminFeaturesState>(
      'toggles a church feature, reloads table, and emits toast',
      build: () {
        when(
          () => supervisionApi.setAdminFeature(
            scope: 'church',
            ref: churchRow.ref,
            key: libraryFeature.key,
            opId: any(named: 'opId'),
            enabled: false,
          ),
        ).thenAnswer((_) async {});
        when(
          () => supervisionApi.getAdminFeatures(),
        ).thenAnswer((_) async => updatedTable);

        return ServantAdminFeaturesCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantAdminFeaturesState(table: initialTable),
      act: (cubit) => cubit.toggleFeature(
        row: churchRow,
        featureKey: libraryFeature.key,
        enabled: false,
      ),
      expect: () => const [
        ServantAdminFeaturesState(isSaving: true, table: initialTable),
        ServantAdminFeaturesState(
          table: updatedTable,
          toastMessage: 'تم إيقاف الميزة لـ كنيسة مارمرقس',
        ),
      ],
      verify: (_) {
        verify(
          () => supervisionApi.setAdminFeature(
            scope: 'church',
            ref: churchRow.ref,
            key: libraryFeature.key,
            opId: any(named: 'opId'),
            enabled: false,
          ),
        );
      },
    );

    blocTest<ServantAdminFeaturesCubit, ServantAdminFeaturesState>(
      'toggles a stage feature and forwards stage scope and ref',
      build: () {
        when(
          () => supervisionApi.setAdminFeature(
            scope: 'stage',
            ref: stageRow.ref,
            key: leaderboardFeature.key,
            opId: any(named: 'opId'),
            enabled: false,
          ),
        ).thenAnswer((_) async {});
        when(
          () => supervisionApi.getAdminFeatures(),
        ).thenAnswer((_) async => initialTable);

        return ServantAdminFeaturesCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantAdminFeaturesState(table: initialTable),
      act: (cubit) => cubit.toggleFeature(
        row: stageRow,
        featureKey: leaderboardFeature.key,
        enabled: false,
      ),
      expect: () => const [
        ServantAdminFeaturesState(isSaving: true, table: initialTable),
        ServantAdminFeaturesState(
          table: initialTable,
          toastMessage: 'تم إيقاف الميزة لـ مرحلة إعدادي',
        ),
      ],
      verify: (_) {
        verify(
          () => supervisionApi.setAdminFeature(
            scope: 'stage',
            ref: stageRow.ref,
            key: leaderboardFeature.key,
            opId: any(named: 'opId'),
            enabled: false,
          ),
        );
      },
    );

    blocTest<ServantAdminFeaturesCubit, ServantAdminFeaturesState>(
      'toggles a service feature and forwards service scope and ref',
      build: () {
        when(
          () => supervisionApi.setAdminFeature(
            scope: 'service',
            ref: serviceRow.ref,
            key: libraryFeature.key,
            opId: any(named: 'opId'),
            enabled: true,
          ),
        ).thenAnswer((_) async {});
        when(
          () => supervisionApi.getAdminFeatures(),
        ).thenAnswer((_) async => initialTable);

        return ServantAdminFeaturesCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantAdminFeaturesState(table: initialTable),
      act: (cubit) => cubit.toggleFeature(
        row: serviceRow,
        featureKey: libraryFeature.key,
        enabled: true,
      ),
      expect: () => const [
        ServantAdminFeaturesState(isSaving: true, table: initialTable),
        ServantAdminFeaturesState(
          table: initialTable,
          toastMessage: 'تم تفعيل الميزة لـ فصل أولى إعدادي',
        ),
      ],
      verify: (_) {
        verify(
          () => supervisionApi.setAdminFeature(
            scope: 'service',
            ref: serviceRow.ref,
            key: libraryFeature.key,
            opId: any(named: 'opId'),
            enabled: true,
          ),
        );
      },
    );

    blocTest<ServantAdminFeaturesCubit, ServantAdminFeaturesState>(
      'updates min independent study year setting and emits toast',
      build: () {
        when(
          () => supervisionApi.setAdminSetting(
            key: ServantAdminFeaturesCubit.minIndependentStudyYearKey,
            opId: any(named: 'opId'),
            value: 10,
          ),
        ).thenAnswer(
          (_) async => const AdminSetting(
            key: ServantAdminFeaturesCubit.minIndependentStudyYearKey,
            value: 10,
          ),
        );

        return ServantAdminFeaturesCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantAdminFeaturesState(
        table: initialTable,
        minIndependentStudyYear: 7,
      ),
      act: (cubit) => cubit.updateMinIndependentStudyYear(10),
      expect: () => [
        const ServantAdminFeaturesState(
          isSaving: true,
          table: initialTable,
          minIndependentStudyYear: 7,
        ),
        ServantAdminFeaturesState(
          table: initialTable,
          minIndependentStudyYear: 10,
          toastMessage:
              'تم تحديث الحد الأدنى لسنة الاستقلالية إلى '
              '${NotebookItemCatalog.studyYearLabel(10)}',
        ),
      ],
    );

    blocTest<ServantAdminFeaturesCubit, ServantAdminFeaturesState>(
      'filters rows by selected scope',
      build: () => ServantAdminFeaturesCubit(supervisionApi: supervisionApi),
      seed: () => const ServantAdminFeaturesState(table: initialTable),
      act: (cubit) => cubit.setScope('stage'),
      expect: () => const [
        ServantAdminFeaturesState(
          selectedScope: 'stage',
          table: initialTable,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.filteredRows, [stageRow]);
      },
    );
  });
}
