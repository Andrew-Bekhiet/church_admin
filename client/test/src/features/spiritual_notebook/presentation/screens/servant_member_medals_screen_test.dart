import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantMemberMedalsScreen', () {
    const earned = EarnedMedal(
      key: 'streak_7',
      category: 'streak',
      grade: 'bronze',
      awardedOn: '2026-11-21',
    );
    const locked = LockedMedal(
      key: 'complete_50',
      category: 'complete_days',
      grade: 'silver',
      progress: MedalProgress(value: 47, goal: 50),
    );
    const unknown = LockedMedal(
      key: 'a_medal_added_later',
      category: 'something_new',
      grade: 'platinum',
    );

    String? nameShownFor(WidgetTester tester, String medalKey) => tester
        .widget<Text>(
          find.byKey(ServantMemberMedalsScreenKeys.nameFor(medalKey)),
        )
        .data;

    testWidgets('medals are named from the catalog by their Core key', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberMedalsScreen(
          firstName: 'مينا',
          medals: MedalCollection(earned: [earned], locked: [locked]),
        ),
      );

      expect(nameShownFor(tester, earned.key), CoreMedal.of(earned.key).name);
      expect(nameShownFor(tester, locked.key), CoreMedal.of(locked.key).name);
    });

    testWidgets('a medal the app does not know never shows its raw key', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberMedalsScreen(
          firstName: 'مينا',
          medals: MedalCollection(earned: [], locked: [unknown]),
        ),
      );

      expect(nameShownFor(tester, unknown.key), CoreMedal.unknown.name);
      expect(find.textContaining(unknown.key), findsNothing);
      expect(find.textContaining(unknown.category), findsNothing);
      expect(find.textContaining(unknown.grade), findsNothing);
    });
  });
}
