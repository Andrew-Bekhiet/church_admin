import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/features/data_entry/domain/models/father.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/unmask_unless_parish_data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const name = ValueKey(#name);

  Future<Finder> pumpNameAndFindItsUnmask(
    WidgetTester tester,
    Viewable object,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: UnmaskUnlessParishData(
          object: object,
          child: Text(object.name, key: name),
        ),
      ),
    );

    return find.ancestor(
      of: find.byKey(name),
      matching: find.byType(SessionReplayUnmask),
    );
  }

  testWidgets("a study year's name is revealed in session replay", (
    tester,
  ) async {
    expect(
      await pumpNameAndFindItsUnmask(
        tester,
        StudyYear(order: 1, name: 'أولى ابتدائي'),
      ),
      findsOneWidget,
    );
  });

  testWidgets("a confession father's name stays masked in session replay", (
    tester,
  ) async {
    expect(
      await pumpNameAndFindItsUnmask(
        tester,
        const Father(id: '1', name: 'أبونا يوحنا'),
      ),
      findsNothing,
    );
  });
}
