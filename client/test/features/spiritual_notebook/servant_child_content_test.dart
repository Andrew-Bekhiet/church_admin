import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const studentCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'ref-1',
    name: 'فصل أولى إعدادي',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const servantsCohort = CoreCohort(
    id: 'cohort-2',
    ref: 'ref-2',
    name: 'خدام إعدادي',
    kind: CoreCohortKind.servants,
    deleted: false,
  );
  const person = ResolvedPersonInfo(
    personRef: 'person-1',
    displayName: 'ماركو مينا',
    isCoreOnly: false,
    phone: '01200000000',
    birthDate: '2012-05-01',
  );
  const summary = PersonSummary(
    personRef: 'person-1',
    linked: true,
    needsEncouragement: false,
    level: 3,
    part: 2,
    streak: 9,
    medals: 4,
    completeDaysLastWeek: 5,
    lastCommunion: '2026-11-29',
    lastConfession: '2026-11-20',
    tree: TreeSnapshot(
      stage: 3,
      daysOnTree: 14,
      thirst: TreeThirst(level: 0, state: TreeThirstState.watered),
      thirsty: false,
      dead: false,
    ),
  );
  const days = [
    DayRangeItem(day: '2026-11-25', complete: true, marked: true),
    DayRangeItem(day: '2026-11-26', complete: false, marked: true),
    DayRangeItem(day: '2026-11-27', complete: false, marked: false),
  ];

  group('ServantChildContent', () {
    testWidgets(
      'renders tree status, stat cards, week strip, medals tile, contact card, '
      'and privacy notice',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantChildContent(
                cohort: studentCohort,
                person: person,
                state: const ServantChildState(
                  summary: summary,
                  last7Days: days,
                ),
                summary: summary,
                onRefresh: () async {},
                onSendEncouragement: () {},
                onOpenMedals: () {},
                onDaySelected: (_) {},
              ),
            ),
          ),
        );

        expect(find.byType(ServantTreeStatusCard), findsOneWidget);
        expect(find.byType(ServantStatCard), findsNWidgets(3));
        expect(find.byType(ServantWeekStrip), findsOneWidget);
        expect(find.text('أوسمة ${person.firstName}'), findsOneWidget);
        expect(find.byType(ServantChildContactCard), findsOneWidget);
        expect(
          find.text('مش بتشوف كتابته ولا خزنته ولا مراجعة نفسه.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows encouragement button and live-region sent banner for a student '
      'cohort when encouragementSent is true',
      (tester) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantChildContent(
                cohort: studentCohort,
                person: person,
                state: const ServantChildState(
                  summary: summary,
                  last7Days: days,
                  encouragementSent: true,
                ),
                summary: summary,
                onRefresh: () async {},
                onSendEncouragement: () {},
                onOpenMedals: () {},
                onDaySelected: (_) {},
              ),
            ),
          ),
        );

        expect(find.byType(FilledButton), findsOneWidget);
        final bannerText = find.text(
          'اتبعتت لـ ${person.firstName}، هتوصله في الإشعارات',
        );
        expect(bannerText, findsOneWidget);
        expect(
          tester.getSemantics(
            find
                .descendant(
                  of: find.byKey(const ValueKey('sent')),
                  matching: find.byType(Semantics),
                )
                .first,
          ),
          isSemantics(isLiveRegion: true),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'hides encouragement button for a servants cohort',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantChildContent(
                cohort: servantsCohort,
                person: person,
                state: const ServantChildState(
                  summary: summary,
                  last7Days: days,
                ),
                summary: summary,
                onRefresh: () async {},
                onSendEncouragement: () {},
                onOpenMedals: () {},
                onDaySelected: (_) {},
              ),
            ),
          ),
        );

        expect(find.byType(FilledButton), findsNothing);
      },
    );
  });
}
