import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/features/data_entry/application/service_edit/service_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/class_edit/class_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year_range.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/object_form_controller.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/person_form_values.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/utils/searchable_dao_list_controller.dart';
import 'package:uuid/uuid.dart' show Uuid;

class ClassFormController extends ObjectFormController<Class> {
  @override
  final Class? savedObject;

  final ServicesDAO _servicesDAO;

  late final gender = AdvancedFieldController<Gender, ObjectEditError>(
    initialValue: initialDraft.serviceGender,
  );
  late final service = AdvancedFieldController<Service?, ObjectEditError>(
    initialValue: initialDraft.service,
    validator: (service) =>
        service == null ? ObjectEditError.serviceRequired : null,
  );
  late final studyYears =
      AdvancedFieldController<StudyYearRange?, ObjectEditError>(
        initialValue: StudyYearRange(
          from: initialDraft.studyYear,
          to: initialDraft.studyYearTo,
        ),
        validator: _invalidStudyYears,
      );

  ClassFormController({
    required ClassEditIntent intent,
    required this._servicesDAO,
    required super.currentUserId,
  }) : savedObject = switch (intent) {
         UpdateClass(:final class$) => class$,
         CreateClass() => null,
       },
       super(
         initialDraft: switch (intent) {
           UpdateClass(:final class$) => class$,
           final CreateClass create => create.draftClass(const Uuid().v4()),
         },
         debugName: 'class',
       ) {
    registerFields([photo, name, gender, service, studyYears, color]);
    studyYears.subscribeToFields([service]);
  }

  ViewableObjectListController<Service> servicesMatching(
    Stream<String?> search,
  ) => SearchableDaoListController.over(_servicesDAO, search);

  @override
  Class toObject() {
    final range = studyYears.fieldValue;
    final chosenService = service.fieldValue;

    return initialDraft.copyWith(
      name: PersonFormValues.text(initialDraft.name, name.fieldValue),
      serviceGender: gender.fieldValue,
      service: chosenService,
      serviceId: chosenService?.id,
      studyYear: range?.from,
      serviceStudyYear: range?.from?.order,
      studyYearTo: range?.to,
      serviceStudyYearTo: range?.to?.order,
      color: color.fieldValue,
    );
  }

  ObjectEditError? _invalidStudyYears(StudyYearRange? range) => switch ((
    range,
    service.fieldValue,
  )) {
    (
      null || StudyYearRange(from: null) || StudyYearRange(to: null),
      _,
    ) =>
      ObjectEditError.studyYearsRequired,
    (
      StudyYearRange(:final from?, :final to?),
      Service(studyYearFrom: final serviceFrom?, studyYearTo: final serviceTo?),
    )
        when from.order <= to.order &&
            (from.order < serviceFrom.order || to.order > serviceTo.order) =>
      ObjectEditError.studyYearsOutsideService,
    (final range, _) => ServiceFormController.partialOrReversedStudyYears(
      range,
    ),
  };
}
