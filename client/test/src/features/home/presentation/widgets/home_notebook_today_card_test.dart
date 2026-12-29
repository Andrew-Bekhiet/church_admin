import 'package:church_admin/src/features/home/presentation/widgets/home_notebook_today_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_water_drop.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/streak_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_water_today.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/home_widget_pump.dart';

void main() {
  const treeStatus = 'بذرة · مروية';
  const water = [
    ServantWaterDrop(label: 'باكر', done: true),
    ServantWaterDrop(label: 'الكتاب', done: true),
    ServantWaterDrop(label: 'النوم', done: false),
  ];
  int opened = 0;

  setUp(() => opened = 0);

  Future<void> pumpCard(
    WidgetTester tester, {
    int streak = 5,
    List<ServantWaterDrop> water = water,
    Widget? tag,
  }) => HomeWidgetPump.pump(
    tester,
    HomeNotebookTodayCard(
      tree: const ColoredBox(color: Colors.green),
      treeStatus: treeStatus,
      streak: streak,
      water: water,
      tag: tag,
      onOpen: () => opened++,
    ),
  );

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data ?? '';

  testWidgets("shows the tree's shape and thirst", (tester) async {
    await pumpCard(tester);

    expect(textOf(tester, HomeNotebookTodayCardKeys.treeStatus), treeStatus);
  });

  testWidgets("shows today's drops, read-only", (tester) async {
    await pumpCard(tester);

    final shown = tester.widget<ServantWaterToday>(
      find.byKey(HomeNotebookTodayCardKeys.water),
    );
    expect(shown.drops, water);
    expect(shown.onTap, isNull);
  });

  testWidgets('a day without drops shows no water', (tester) async {
    await pumpCard(tester, water: const []);

    expect(find.byKey(HomeNotebookTodayCardKeys.water), findsNothing);
  });

  testWidgets('shows the streak in words', (tester) async {
    await pumpCard(tester);

    expect(
      textOf(tester, HomeNotebookTodayCardKeys.streak),
      5.streakInWords,
    );
  });

  testWidgets('hides the streak at zero', (tester) async {
    await pumpCard(tester, streak: 0);

    expect(find.byKey(HomeNotebookTodayCardKeys.streak), findsNothing);
  });

  testWidgets('shows the tree and the tag when given', (tester) async {
    await pumpCard(tester, tag: const SpiritualNotebookTag.beta());

    expect(find.byKey(HomeNotebookTodayCardKeys.tree), findsOneWidget);
    expect(find.byKey(HomeNotebookTodayCardKeys.tag), findsOneWidget);
  });

  testWidgets('omits the tag when none is given', (tester) async {
    await pumpCard(tester);

    expect(find.byKey(HomeNotebookTodayCardKeys.tag), findsNothing);
  });

  testWidgets('the open button opens the notebook', (tester) async {
    await pumpCard(tester);
    await tester.tap(find.byKey(HomeNotebookTodayCardKeys.openButton));

    expect(opened, 1);
  });

  testWidgets('tapping the card body, drops included, opens the notebook', (
    tester,
  ) async {
    await pumpCard(tester);
    await tester.tap(find.byKey(HomeNotebookTodayCardKeys.treeStatus));
    await tester.tap(find.byKey(HomeNotebookTodayCardKeys.water));

    expect(opened, 2);
  });

  testWidgets('exposes a single tap action to accessibility', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await pumpCard(tester);

      final root = tester.getSemantics(
        find.byKey(HomeNotebookTodayCardKeys.self),
      );
      final pending = [root];
      int tapActions = 0;
      while (pending.isNotEmpty) {
        final node = pending.removeLast();
        if (node.getSemanticsData().hasAction(SemanticsAction.tap)) {
          tapActions++;
        }
        node.visitChildren((child) {
          pending.add(child);

          return true;
        });
      }

      expect(tapActions, 1);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('does not overflow at 360 px width', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpCard(
      tester,
      streak: 11,
      tag: const SpiritualNotebookTag.beta(),
    );

    expect(tester.takeException(), isNull);
  });
}
