import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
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
