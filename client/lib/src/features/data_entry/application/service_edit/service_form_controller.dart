import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/default_meeting_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/default_meeting_owner.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/object_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_form_values.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year_range.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/data_entry/domain/service_edit/service_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/data_entry/utils/searchable_dao_list_controller.dart';
import 'package:uuid/uuid.dart' show Uuid;

class ServiceFormController extends ObjectFormController<Service>
    implements DefaultMeetingOwner<Service> {
  static ObjectEditError? partialOrReversedStudyYears(StudyYearRange? range) =>
      switch (range) {
        null || StudyYearRange(from: null, to: null) => null,
        StudyYearRange(from: null) ||
        StudyYearRange(to: null) => ObjectEditError.studyYearsRequired,
        StudyYearRange(
          from: StudyYear(order: final from),
          to: StudyYear(order: final to),
        )
            when from > to =>
          ObjectEditError.studyYearsReversed,
        _ => null,
      };

  @override
  final Service? savedObject;
  final ServicesDAO _servicesDAO;

  late final DefaultMeetingFormController? defaultMeeting = isCreate
      ? DefaultMeetingFormController(ownerName: name)
      : null;
  late final nextService = AdvancedFieldController<Service?, ObjectEditError>(
    initialValue: initialDraft.nextService,
  );
  late final studyYears =
      AdvancedFieldController<StudyYearRange?, ObjectEditError>(
        initialValue: switch (initialDraft) {
          Service(studyYearFrom: null, studyYearTo: null) => null,
          Service(:final studyYearFrom, :final studyYearTo) => StudyYearRange(
            from: studyYearFrom,
            to: studyYearTo,
          ),
        },
        validator: partialOrReversedStudyYears,
      );

  ServiceFormController({
    required ServiceEditIntent intent,
    required this._servicesDAO,
    required super.currentUserId,
  }) : savedObject = switch (intent) {
         UpdateService(:final service) => service,
         CreateService() => null,
       },
       super(
         initialDraft: switch (intent) {
           UpdateService(:final service) => service,
           final CreateService create => create.draftService(
             const Uuid().v4(),
           ),
         },
         debugName: 'service',
       ) {
    registerFields([photo, name, nextService, studyYears, color]);
    if (defaultMeeting case final defaultMeeting?) addSubform(defaultMeeting);
  }

  ViewableObjectListController<Service> servicesMatching(
    Stream<String?> search,
  ) => SearchableDaoListController.over(_servicesDAO, search);

  @override
  Service toObject() {
    final range = studyYears.fieldValue;
    final next = nextService.fieldValue;

    return initialDraft.copyWith(
      name: PersonFormValues.text(initialDraft.name, name.fieldValue),
      nextService: next,
      nextServiceId: next?.id,
      studyYearFrom: range?.from,
      studyYearFromId: range?.from?.order,
      studyYearTo: range?.to,
      studyYearToId: range?.to?.order,
      color: color.fieldValue,
    );
  }

  @override
  Meeting? draftDefaultMeetingOf(Service created) => defaultMeeting?.draftFor(
    id: const Uuid().v4(),
    owner: created,
    serviceId: created.id,
  );

  @override
  Service withIdAndDefaultMeeting(
    Service edited, {
    required String id,
    required Meeting? defaultMeeting,
  }) => edited.copyWith(id: id, defaultMeeting: defaultMeeting);
}
