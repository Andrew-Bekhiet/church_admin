import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_class_tab.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_class_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_cohort_people_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_class_tabs.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/class_screen_fixtures.dart';
import '../../support/fake_core_server.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const summaryPath = '/v1/cohorts/cohort-1/summary';
  const memberRef = 'person-1';

  late FakeCoreServer server;
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  setUpAll(() {
    registerFallbackValue(<String>[]);
    registerFallbackValue(Person(id: '', name: ''));
  });

  setUp(() {
    server = FakeCoreServer()
      ..reply(summaryPath, [
        const FakeCoreReply(200, {
          'cohort_id': 'cohort-1',
          'day': '2026-12-01',
          'items': [
            {
              'person_ref': memberRef,
              'linked': true,
              'days_7d': [true, true, false, true, true, false, true],
              'tree': {
                'stage': 2,
                'shape': 'seed',
                'thirst_level': 2,
                'thirsty_since': '2026-11-29T22:00:00.000Z',
              },
              'tree_thirst_state': 'thirsty',
            },
          ],
        }),
      ])
      ..reply('/v1/cohorts/cohort-1/link-requests', [
        const FakeCoreReply(200, {'items': []}),
      ])
      ..reply('/v1/cohorts/cohort-1/edit-requests', [
        const FakeCoreReply(200, {'items': []}),
      ]);
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    when(
      () => bootstrap.load(force: any(named: 'force')),
    ).thenAnswer((_) async {});
    when(() => bootstrap.requestCohorts).thenReturn(const [classCohort]);
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [classCohort],
        selectedCohort: classCohort,
        pendingRequestsCount: 2,
      ),
    );
  });
  tearDown(defaultTearDown);

  testWidgets('«فصلي» holds its place while the classes are read', (
    tester,
  ) async {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoading(),
    );
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());

    expect(
      find.descendant(
        of: find.byKey(ServantClassScreenKeys.loading),
        matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
      ),
      findsOneWidget,
    );
  });

  testWidgets('while follow-up is on, «فصلي» opens on «المتابعة» with each '
      "member's tree and last seven days", (tester) async {
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(
      find.byKey(ServantMemberTileKeys.treeFor(memberRef)),
      findsOneWidget,
    );
    expect(
      find.byKey(ServantMemberTileKeys.lastDaysFor(memberRef)),
      findsOneWidget,
    );
  });

  testWidgets("while follow-up is on, the header counts the class's members", (
    tester,
  ) async {
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(ServantCohortHeaderKeys.kindLine)).data,
      '${classCohort.kind.label}، ${1.inArabicDigits} مخدوم',
    );
  });

  testWidgets('while follow-up is off, «فصلي» opens on «المخدومين» and '
      'nothing reaches the Core', (tester) async {
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: false,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(find.byKey(ServantCohortPeopleViewKeys.people), findsOneWidget);
    expect(server.requests, isEmpty);
  });

  testWidgets('while follow-up is off, «المتابعة» is tagged «قريبا» and does '
      'not open', (tester) async {
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: false,
    );
    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(ServantClassTabsKeys.tabFor(ServantClassTab.followUp)),
    );
    await tester.pumpAndSettle();

    final tag = find.descendant(
      of: find.byKey(ServantClassTabsKeys.tabFor(ServantClassTab.followUp)),
      matching: find.byKey(SpiritualNotebookTagKeys.label),
    );
    expect(tester.widget<Text>(tag).data, 'قريبا');
    expect(find.byKey(ServantCohortPeopleViewKeys.people), findsOneWidget);
  });

  testWidgets('«الطلبات» counts the shown class, not what the bell counts', (
    tester,
  ) async {
    server.reply('/v1/cohorts/cohort-1/link-requests', [
      const FakeCoreReply(200, {
        'items': [
          {'id': 'link-1', 'state': 'pending', 'tier': 'high'},
        ],
      }),
    ]);
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(
            find.byKey(ServantClassTabsKeys.labelFor(ServantClassTab.requests)),
          )
          .data,
      'الطلبات (١)',
    );
  });

  testWidgets('at phone width «الطلبات» shows its count whole in its tab', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    server.reply('/v1/cohorts/cohort-1/link-requests', [
      const FakeCoreReply(200, {
        'items': [
          {'id': 'link-1', 'state': 'pending', 'tier': 'high'},
        ],
      }),
    ]);
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    final labelFinder = find.byKey(
      ServantClassTabsKeys.labelFor(ServantClassTab.requests),
    );
    final label = tester.renderObject<RenderParagraph>(
      find.descendant(of: labelFinder, matching: find.byType(RichText)),
    );
    final shown = tester.getRect(labelFinder);
    expect(
      label.size.width,
      greaterThanOrEqualTo(label.getMaxIntrinsicWidth(double.infinity)),
    );
    expect(
      tester
          .getRect(
            find.byKey(ServantClassTabsKeys.tabFor(ServantClassTab.requests)),
          )
          .intersect(shown),
      shown,
    );
  });

  testWidgets('with no request waiting, «الطلبات» shows no count', (
    tester,
  ) async {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [classCohort],
        selectedCohort: classCohort,
      ),
    );
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(
            find.byKey(ServantClassTabsKeys.labelFor(ServantClassTab.requests)),
          )
          .data,
      'الطلبات',
    );
  });

  testWidgets("while group rules are on, the header offers the class's rules", (
    tester,
  ) async {
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
      groupRulesOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(find.byKey(ServantCohortHeaderKeys.rulesButton), findsOneWidget);
  });

  testWidgets('while group rules are off, the header has no rules button', (
    tester,
  ) async {
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(find.byKey(ServantCohortHeaderKeys.rulesButton), findsNothing);
  });

  testWidgets('classes that fail to load offer to retry, not «no classes»', (
    tester,
  ) async {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapFailed(
        error: CoreNetworkException(message: 'Offline'),
      ),
    );
    ClassScreenFixtures.overrideProviders(
      server: server,
      bootstrap: bootstrap,
      followUpOn: true,
    );

    await SpiritualNotebookTestApp.pump(tester, const ServantClassScreen());
    await tester.pumpAndSettle();

    expect(find.byKey(ServantClassScreenKeys.loadFailed), findsOneWidget);
    expect(find.byKey(ServantClassScreenKeys.emptyState), findsNothing);
  });
}
