import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/follow_servants_drawer_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const servants = CoreCohort(
    id: 'cohort-servants',
    ref: 'srv:service-1',
    name: 'خدام ثانوي',
    kind: CoreCohortKind.servants,
    parentRef: 'svc:service-1',
    deleted: false,
  );
  const otherServants = CoreCohort(
    id: 'cohort-servants-2',
    ref: 'srv:service-2',
    name: 'خدام إعدادي',
    kind: CoreCohortKind.servants,
    parentRef: 'svc:service-2',
    deleted: false,
  );
  const gone = CoreCohort(
    id: 'cohort-servants-gone',
    ref: 'srv:service-1',
    name: 'خدام اتشالوا',
    kind: CoreCohortKind.servants,
    parentRef: 'svc:service-1',
    deleted: true,
  );
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    parentRef: 'svc:service-1',
    deleted: false,
  );
  const leader = CoreUserRole(
    isPriest: false,
    churchWide: {},
    byCohortRef: {
      'svc:service-1': {
        CoreServantPermission.view,
        CoreServantPermission.followServants,
      },
    },
  );
  const classServant = CoreUserRole(
    isPriest: false,
    churchWide: {},
    byCohortRef: {
      'svc:service-1': {CoreServantPermission.view},
    },
  );

  late List<CoreCohort> selected;
  late int opened;

  Future<void> pump(
    WidgetTester tester, {
    CoreUserRole role = leader,
    SpiritualNotebookBootstrapState state =
        const SpiritualNotebookBootstrapLoaded(
          cohorts: [classCohort, servants],
        ),
    bool followUpOn = true,
  }) {
    selected = [];
    opened = 0;
    final bootstrap = MockSpiritualNotebookBootstrapCubit();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: state,
    );
    when(() => bootstrap.selectCohort(any())).thenAnswer(
      (call) => selected.add(call.positionalArguments.single as CoreCohort),
    );
    initGlobalProviderContainer([
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: followUpOn),
      ),
    ]);

    return SpiritualNotebookTestApp.pump(
      tester,
      FollowServantsDrawerEntry(role: role, onOpen: () => opened++),
    );
  }

  SpiritualNotebookBootstrapState loaded(List<CoreCohort> cohorts) =>
      SpiritualNotebookBootstrapLoaded(cohorts: cohorts);

  final row = find.byKey(FollowServantsDrawerEntryKeys.self);

  setUpAll(() => registerFallbackValue(classCohort));
  tearDown(defaultTearDown);

  group('FollowServantsDrawerEntry', () {
    testWidgets('selects the servants cohort, then opens it', (tester) async {
      await pump(tester);

      await tester.tap(row);

      expect(selected, [servants]);
      expect(opened, 1);
    });

    testWidgets('is hidden from a servant who follows no servants', (
      tester,
    ) async {
      await pump(tester, role: classServant);

      expect(row, findsNothing);
    });

    testWidgets('is hidden while follow-up is off', (tester) async {
      await pump(tester, followUpOn: false);

      expect(row, findsNothing);
    });

    for (final (name, state) in [
      ('there is no servants cohort', loaded(const [classCohort])),
      ('the servants cohort is deleted', loaded(const [gone])),
      (
        'the cohorts are not loaded yet',
        const SpiritualNotebookBootstrapLoading(),
      ),
    ]) {
      testWidgets('is hidden, taking no room, while $name', (tester) async {
        await pump(tester, state: state);

        expect(row, findsNothing);
        expect(
          tester.getSize(find.byType(FollowServantsDrawerEntry)).height,
          0,
        );
      });
    }

    testWidgets('keeps the servants cohort that is selected', (tester) async {
      await pump(
        tester,
        role: const CoreUserRole(
          isPriest: false,
          churchWide: {},
          byCohortRef: {
            'svc:service-1': {CoreServantPermission.followServants},
            'svc:service-2': {CoreServantPermission.followServants},
          },
        ),
        state: const SpiritualNotebookBootstrapLoaded(
          cohorts: [servants, otherServants],
          selectedCohort: otherServants,
        ),
      );

      await tester.tap(row);

      expect(selected, [otherServants]);
    });

    testWidgets('takes the first of several servants cohorts he follows', (
      tester,
    ) async {
      await pump(
        tester,
        state: loaded(const [gone, otherServants, servants]),
      );

      await tester.tap(row);

      expect(selected, [servants]);
    });
  });
}
