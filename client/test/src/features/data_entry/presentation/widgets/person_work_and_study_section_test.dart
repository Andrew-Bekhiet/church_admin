import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shown_texts.dart';

void main() {
  const discipline = Discipline(id: 'civil', name: 'هندسة مدنية');
  final employed = Person(
    id: 'person-id',
    name: 'مينا',
    discipline: discipline,
  );

  Future<void> showWorkAndStudyOf(WidgetTester tester, Person person) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PersonWorkAndStudySection(person: person)),
        ),
      );

  List<String?> shownDisciplineTexts(WidgetTester tester) => tester.textsIn(
    find.byKey(PersonWorkAndStudySectionKeys.discipline),
  );

  testWidgets("a working person's discipline is shown", (tester) async {
    await showWorkAndStudyOf(tester, employed);

    expect(shownDisciplineTexts(tester), contains(discipline.name));
  });

  testWidgets("a university student's discipline is shown", (tester) async {
    await showWorkAndStudyOf(
      tester,
      employed.copyWith(
        workStatus: WorkStatus.student,
        studyYear: StudyYear(order: 13, name: 'أولى جامعة'),
      ),
    );

    expect(shownDisciplineTexts(tester), contains(discipline.name));
  });

  testWidgets('a school student has no discipline to show', (tester) async {
    await showWorkAndStudyOf(
      tester,
      employed.copyWith(
        workStatus: WorkStatus.student,
        studyYear: StudyYear(order: 12, name: 'ثالثة ثانوي'),
      ),
    );

    expect(find.byKey(PersonWorkAndStudySectionKeys.school), findsOneWidget);
    expect(find.byKey(PersonWorkAndStudySectionKeys.discipline), findsNothing);
  });
}
