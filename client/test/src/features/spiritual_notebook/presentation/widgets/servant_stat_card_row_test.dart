import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  testWidgets('every card is as tall as the one whose label takes two lines', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(240, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const oneLine = ServantStatCard(value: '٢', label: 'وسام');
    const twoLines = ServantStatCard(value: '٢', label: 'شجرتهم عطشانة');

    await SpiritualNotebookTestApp.pump(
      tester,
      ListView(
        children: const [
          ServantStatCardRow(cards: [oneLine, twoLines]),
        ],
      ),
    );

    final oneLineCard = tester.getRect(find.byWidget(oneLine));
    final twoLinesCard = tester.getRect(find.byWidget(twoLines));
    expect(
      (oneLineCard.top, oneLineCard.bottom),
      (twoLinesCard.top, twoLinesCard.bottom),
    );
  });
}
