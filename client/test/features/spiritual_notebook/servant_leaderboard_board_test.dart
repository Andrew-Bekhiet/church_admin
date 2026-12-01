import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const parts = LeaderboardParts(
    itemsDone: 20,
    itemsPoints: 40,
    completeDays: 5,
    completeDaysPoints: 25,
    books: 1,
    booksPoints: 10,
  );
  const firstEntry = LeaderboardEntry(
    rank: 1,
    name: 'ماركو مينا',
    points: 120,
    me: false,
    parts: parts,
    personRef: 'person-1',
  );
  const secondEntry = LeaderboardEntry(
    rank: 2,
    name: 'مريم جرجس',
    points: 95,
    me: false,
    parts: parts,
    personRef: 'person-2',
  );
  const thirdEntry = LeaderboardEntry(
    rank: 3,
    name: 'كيرلس بولس',
    points: 80,
    me: false,
    parts: parts,
    personRef: 'person-3',
  );
  const fourthEntry = LeaderboardEntry(
    rank: 4,
    name: 'دميانة عادل',
    points: 60,
    me: false,
    parts: parts,
    personRef: 'person-4',
  );
  const boardData = LeaderboardData(
    period: 'year',
    studyYears: [1, 2],
    items: [firstEntry, secondEntry, thirdEntry, fourthEntry],
  );

  group('ServantLeaderboardBoard', () {
    testWidgets(
      'renders podium top-three entries and the complete ranked list',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantLeaderboardBoard(
                  data: boardData,
                  onEntryTap: (_) {},
                ),
              ),
            ),
          ),
        );

        expect(find.byType(InkWell), findsNWidgets(7));
        expect(find.byType(ListTile), findsNWidgets(4));
        expect(find.text(firstEntry.name), findsNWidgets(2));
        expect(find.text(secondEntry.name), findsNWidgets(2));
        expect(find.text(thirdEntry.name), findsNWidgets(2));
        expect(find.text(fourthEntry.name), findsOneWidget);
      },
    );

    testWidgets(
      'invokes onEntryTap when tapping a podium entry or a list tile',
      (tester) async {
        final tapped = <LeaderboardEntry>[];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantLeaderboardBoard(
                  data: boardData,
                  onEntryTap: tapped.add,
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('${firstEntry.points} نقطة'));
        await tester.pump();
        await tester.tap(find.text(fourthEntry.name));
        await tester.pump();

        expect(tapped, [firstEntry, fourthEntry]);
      },
    );

    testWidgets(
      'meets 48dp minimum touch targets and exposes semantic labels and hints',
      (tester) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantLeaderboardBoard(
                  data: boardData,
                  onEntryTap: (_) {},
                ),
              ),
            ),
          ),
        );

        for (final inkWell in find.byType(InkWell).evaluate()) {
          final box = inkWell.renderObject as RenderBox?;
          expect(box, isNotNull);
          expect(box?.size.width, greaterThanOrEqualTo(48));
          expect(box?.size.height, greaterThanOrEqualTo(48));
        }

        final podiumSemantics = tester.getSemantics(
          find.ancestor(
            of: find.text('${firstEntry.points} نقطة'),
            matching: find.byType(InkWell),
          ),
        );
        expect(
          podiumSemantics.label,
          contains(
            'المركز ${firstEntry.rank}، ${firstEntry.name}، ${firstEntry.points} نقطة',
          ),
        );
        expect(podiumSemantics.hint, 'اضغط لعرض تفاصيل النقط');

        final listTileSemantics = tester.getSemantics(
          find
              .ancestor(
                of: find.ancestor(
                  of: find.text(fourthEntry.name),
                  matching: find.byType(ListTile),
                ),
                matching: find.byType(Semantics),
              )
              .first,
        );
        expect(
          listTileSemantics.label,
          contains(
            'المركز ${fourthEntry.rank}، ${fourthEntry.name}، ${fourthEntry.points} نقطة',
          ),
        );
        expect(listTileSemantics.hint, 'اضغط لعرض تفاصيل النقط');

        handle.dispose();
      },
    );
  });
}
