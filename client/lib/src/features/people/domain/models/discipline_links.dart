import 'package:church_admin/src/features/advanced_search/domain/models/dot_field.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:equatable/equatable.dart';

class DisciplineLinks with Equatable {
  final Qualification? qualification;
  final College? college;

  bool get isEmpty => qualification == null && college == null;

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
