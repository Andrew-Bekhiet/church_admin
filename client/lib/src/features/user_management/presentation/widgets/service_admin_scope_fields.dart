import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/gender_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_field.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/user_management/data/models/user_admin_scope.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ServiceAdminScopeFields extends ConsumerWidget {
  final UserAdminScope userAdminScope;
  final void Function(UserAdminScope) onChanged;

  const ServiceAdminScopeFields({
    required this.userAdminScope,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).userManagement;
    final databaseService = ref.read(databaseServiceProvider);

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
              objectsPaginatableStream: databaseService.metadata.studyYears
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
            builder: (_, state) => Text(
              state.value?.name ??
                  texts.serviceScopeFields.allStudyYearsInService,
              key: ServiceAdminScopeFieldsKeys.studyYearLabel,
            ),
            initialValue: userAdminScope.studyYear,
            dialogFieldLabel: texts.serviceScopeFields.studyYear,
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
            anyLabel: Translations.of(context).entityKit
                .genderGroup(gender: .any),
            maleLabel: Translations.of(context).entityKit
                .genderGroup(gender: .male),
            femaleLabel: Translations.of(context).entityKit
                .genderGroup(gender: .female),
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
