import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/presentation/utils/service_permission_description.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final studyYear = StudyYear(order: 3, name: 'ثالثة');

  group('a service permission describes', () {
    for (final (studyYear, gender, description) in [
      (null, Gender.any, '(جميع البيانات داخل الخدمة)'),
      (null, Gender.male, '(جميع البنين في الخدمة)'),
      (null, Gender.female, '(جميع البنات داخل الخدمة)'),
      (studyYear, Gender.any, '(جميع بيانات ثالثة)'),
      (studyYear, Gender.female, '(ثالثة بنات)'),
    ]) {
      test('${studyYear?.name ?? 'every study year'} and ${gender.name} '
          'as $description', () {
        final permission = AdminOnData(
          permissionId: 'permission-id',
          serviceStudyYearData: studyYear,
          serviceGender: gender,
        );

        expect(
          permission.servicePermissionIn(AppLocale.arEg.buildSync()),
          description,
        );
      });
    }
  });
}
