import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/discipline_links.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bachelor = Qualification(id: 'bachelor', name: 'بكالوريوس');
  const diploma = Qualification(id: 'diploma', name: 'دبلوم');
  const commerce = College(id: 'commerce', name: 'تجارة');
  const engineering = College(id: 'engineering', name: 'هندسة');
  const bachelorOrCommerce = DisciplineLinks(
    qualification: bachelor,
    college: commerce,
  );

  final cases =
      <({String description, DisciplineLinks linkedTo, bool isMatched})>[
        (
          description: 'the qualification alone',
          linkedTo: const DisciplineLinks(qualification: bachelor),
          isMatched: true,
        ),
        (
          description: 'the college alone',
          linkedTo: const DisciplineLinks(college: commerce),
          isMatched: true,
        ),
        (
          description: 'the qualification and another college',
          linkedTo: const DisciplineLinks(
            qualification: bachelor,
            college: engineering,
          ),
          isMatched: true,
        ),
        (
          description: 'another qualification and another college',
          linkedTo: const DisciplineLinks(
            qualification: diploma,
            college: engineering,
          ),
          isMatched: false,
        ),
        (
          description: 'another qualification alone',
          linkedTo: const DisciplineLinks(qualification: diploma),
          isMatched: false,
        ),
      ];

  for (final (:description, :linkedTo, :isMatched) in cases) {
    test('a qualification and a college ${isMatched ? 'match' : 'do not match'}'
        ' a discipline linked to $description', () {
      final discipline = Discipline(
        id: 'accounting',
        name: 'محاسبة',
        qualification: linkedTo.qualification,
        college: linkedTo.college,
      );

      expect(bachelorOrCommerce.matches(discipline), isMatched);
    });
  }

  test('no qualification and no college match no discipline', () {
    const accounting = Discipline(
      id: 'accounting',
      name: 'محاسبة',
      qualification: bachelor,
    );

    expect(const DisciplineLinks().matches(accounting), isFalse);
  });
}
