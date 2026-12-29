import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/service_hierarchy_classes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';

void main() {
  final third = StudyYear(order: 3, name: 'ثالثة');
  final fourth = StudyYear(order: 4, name: 'رابعة');

  Class class$(String name, {StudyYear? from, StudyYear? to}) => Class(
    id: name,
    name: name,
    studyYear: from,
    studyYearTo: to ?? from,
  );

  Future<void> showClassesOf(WidgetTester tester, List<Class> classes) =>
      tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: Scaffold(
            body: ServiceHierarchyClasses(
              animationValue: 1,
              service: Service(
                id: 'service-id',
                name: 'ابتدائي',
                classes: classes,
              ),
              classBuilder: (
                context, {
                required $class,
                required service,
                required studyYear,
              }) => Text($class.name, key: ValueKey($class.id)),
            ),
          ),
        ),
      );

  testWidgets(
    'classes spanning the same study years are grouped apart from single-year classes',
    (tester) async {
      await showClassesOf(tester, [
        class$('كشافة', from: third, to: fourth),
        class$('ثالثة أ', from: third),
        class$('كورال', from: third, to: fourth),
        class$('ثالثة ب', from: third),
      ]);

      expect(
        tester.textIn(
          find.byKey(
            ServiceHierarchyClassesKeys.studyYearTitleFor(
              third,
              fourth.order,
            ),
          ),
        ),
        'ثالثة - رابعة',
      );
      expect(
        tester.textIn(
          find.byKey(
            ServiceHierarchyClassesKeys.studyYearTitleFor(
              third,
              third.order,
            ),
          ),
        ),
        third.name,
      );
    },
  );

  testWidgets('classes without a study year are listed beside the others', (
    tester,
  ) async {
    final choir = class$('كورال');
    final scouts = class$('كشافة');
    final graded = class$('ثالثة أ', from: third);

    await showClassesOf(tester, [choir, graded, scouts]);

    for (final shown in [choir, graded, scouts]) {
      expect(find.byKey(ValueKey(shown.id)), findsOneWidget);
    }
  });
}
