import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/default_meeting_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/default_meeting_owner.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/object_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_form_values.dart';
import 'package:church_admin/src/features/data_entry/domain/group_edit/group_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/data_entry/utils/searchable_dao_list_controller.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:uuid/uuid.dart' show Uuid;

class GroupFormController extends ObjectFormController<Group>
    implements DefaultMeetingOwner<Group> {
  @override
  final Group? savedObject;

  final ServicesDAO _servicesDAO;

  late final DefaultMeetingFormController? defaultMeeting = isCreate
      ? DefaultMeetingFormController(ownerName: name)
      : null;
  late final service = AdvancedFieldController<Service?, ObjectEditError>(
    initialValue: initialDraft.service,
    validator: (service) =>
        service == null ? ObjectEditError.serviceRequired : null,
  );
  late final validity =
      AdvancedFieldController<DateTimeRange?, ObjectEditError>(
        initialValue: initialDraft.validity,
      );

  GroupFormController({
    required GroupEditIntent intent,
    required this._servicesDAO,
    required super.currentUserId,
  }) : savedObject = switch (intent) {
         UpdateGroup(:final group) => group,
         CreateGroup() => null,
       },
       super(
         initialDraft: switch (intent) {
           UpdateGroup(:final group) => group,
           final CreateGroup create => create.draftGroup(const Uuid().v4()),
         },
         debugName: 'group',
       ) {
    registerFields([photo, name, service, validity, color]);
    if (defaultMeeting case final defaultMeeting?) addSubform(defaultMeeting);
  }

  ViewableObjectListController<Service> servicesMatching(
    Stream<String?> search,
  ) => SearchableDaoListController.over(_servicesDAO, search);

  @override
  Group toObject() => initialDraft.copyWith(
    name: PersonFormValues.text(initialDraft.name, name.fieldValue),
    service: service.fieldValue,
    serviceId: service.fieldValue?.id,
    validity: validity.fieldValue,
    color: color.fieldValue,
  );

  @override
  Meeting? draftDefaultMeetingOf(Group created) => defaultMeeting?.draftFor(
    id: const Uuid().v4(),
    owner: created,
    groupId: created.id,
  );

  @override
  Group withIdAndDefaultMeeting(
    Group edited, {
    required String id,
    required Meeting? defaultMeeting,
  }) => edited.copyWith(id: id, defaultMeeting: defaultMeeting);
}
