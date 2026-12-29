import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_data.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_parts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_leaderboard_board.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ServantLeaderboardBoard', () {
    final entries = [
      for (int rank = 1; rank <= 4; rank++)
        LeaderboardEntry(
          rank: rank,
          name: 'مخدوم $rank',
          points: 100 - rank,
          me: false,
          parts: LeaderboardParts.fromJson(const {}),
        ),
    ];
    final board = LeaderboardData(
      period: LeaderboardPeriod.year,
      studyYears: const [4],
      items: entries,
    );

    testWidgets('the first three stand on the podium and everyone is listed', (
      tester,
    ) async {
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantLeaderboardBoard(data: board, onEntryTap: (_) {}),
              ),
            ),
          ),
        ),
      );

      for (final (position, _) in board.items.indexed) {
        expect(
          find.byKey(ServantLeaderboardBoardKeys.podiumFor(position)),
          position < 3 ? findsOneWidget : findsNothing,
        );
        expect(
          find.byKey(ServantLeaderboardBoardKeys.rowFor(position)),
          findsOneWidget,
        );
      }
    });

    testWidgets('tapping a podium entry or a row opens that entry', (
      tester,
    ) async {
      final tapped = <LeaderboardEntry>[];

      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantLeaderboardBoard(
                  data: board,
                  onEntryTap: tapped.add,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(ServantLeaderboardBoardKeys.podiumFor(0)));
      await tester.tap(find.byKey(ServantLeaderboardBoardKeys.rowFor(3)));

      expect(tapped, [board.items[0], board.items[3]]);
    });

    testWidgets('a podium entry is a 48dp button named by its place and '
        'points', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantLeaderboardBoard(data: board, onEntryTap: (_) {}),
              ),
            ),
          ),
        ),
      );

      final first = board.items.first;
      final podium = find.byKey(ServantLeaderboardBoardKeys.podiumFor(0));
      expect(tester.getSize(podium).height, greaterThanOrEqualTo(48));
      expect(
        tester.getSemantics(podium),
        isSemantics(
          label:
              'المركز ${first.rank.inArabicDigits}، ${first.name}، '
              '${first.points.inArabicDigits} نقطة',
          hint: 'اضغط لعرض تفاصيل النقط',
          isButton: true,
        ),
      );
      handle.dispose();
    });
  });
}
