import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class DisciplineLinks with Equatable {
  final Qualification? qualification;
  final College? college;

  bool get isEmpty => qualification == null && college == null;

  bool get canMatchRepeatedNames =>
      (qualification == null) == (college == null);

  List<Filter> get filters => [
    if (!isEmpty)
      Filter(const DotField(), LogicalOperator.or, [
        if (qualification case final qualification?)
          Filter(DisciplineFields().qualification, MultiSelectOperator.anyOf, [
            qualification,
          ]),
        if (college case final college?)
          Filter(DisciplineFields().college, MultiSelectOperator.anyOf, [
            college,
          ]),
      ]),
  ];

  @override
  List<Object?> get props => [qualification, college];

  const DisciplineLinks({this.qualification, this.college});

  bool matches(Discipline discipline) =>
      (qualification != null &&
          discipline.qualification?.id == qualification?.id) ||
      (college != null && discipline.college?.id == college?.id);
}
