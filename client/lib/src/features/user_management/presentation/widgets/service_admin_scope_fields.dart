import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ServiceAdminScopeFields extends StatelessWidget {
  final UserAdminScope userAdminScope;
  final void Function(UserAdminScope) onChanged;

  const ServiceAdminScopeFields({
    required this.userAdminScope,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final (:studyYearFrom, :studyYearTo) = switch (userAdminScope.object) {
      Service(:final studyYearFrom, :final studyYearTo) => (
        studyYearFrom: studyYearFrom,
        studyYearTo: studyYearTo,
      ),
      _ => (studyYearFrom: null, studyYearTo: null),
    };

    return Row(
      spacing: 2,
      children: [
        Expanded(
          flex: 3,
          child: ObjectSelectionField(
            key: ValueKey(userAdminScope.studyYear?.order),
            listController: (searchQuery) => ViewableObjectListController(
              objectsPaginatableStream: DatabaseService.I.metadata.studyYears
                  .streamAll(
                    searchQuery: searchQuery,
                    where: Stream.value([
                      if (studyYearFrom != null)
                        Filter(
                          StudyYearFields().order,
                          PrimitiveOperator.gte,
                          studyYearFrom.order,
                        ),
                      if (studyYearTo != null)
                        Filter(
                          StudyYearFields().order,
                          PrimitiveOperator.lte,
                          studyYearTo.order,
                        ),
                    ]),
                  ),
            ),
            builder: (context, state) => Text(
              state.value?.name ?? 'جميع السنوات الدراسية في الخدمة',
              key: ServiceAdminScopeFieldsKeys.studyYearLabel,
            ),
            initialValue: userAdminScope.studyYear,
            dialogFieldLabel: 'السنة الدراسية',
            decoration: const InputDecoration(labelText: ''),
            onChanged: (value) =>
                onChanged(userAdminScope.copyWith(studyYear: value)),
          ),
        ),
        Expanded(
          flex: 2,
          child: GenderField(
            type: GenderFieldType.dropdown,
            allowsAny: true,
            anyLabel: Gender.any.groupLabel,
            maleLabel: Gender.male.groupLabel,
            femaleLabel: Gender.female.groupLabel,
            initialValue: userAdminScope.gender,
            onChanged: (value) =>
                onChanged(userAdminScope.copyWith(gender: value)),
          ),
        ),
      ],
    );
  }
}

abstract final class ServiceAdminScopeFieldsKeys extends WidgetKeys {
  static const Key studyYearLabel = ValueKey((
    ServiceAdminScopeFieldsKeys,
    #studyYearLabel,
  ));
}
