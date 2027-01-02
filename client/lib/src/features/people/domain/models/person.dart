import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/models/local_date_time_converter.dart';
import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/birthday_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/boolean_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/color_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_range_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_time_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/gender_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/spatial_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_analysis/data/models/aggregate_data.dart';
import 'package:church_admin/src/features/data_analysis/data/models/history_aggregate_data.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/data_checks/domain/models/has_data_check.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender_is_male_converter.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/families/domain/models/church.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/families/domain/models/martial_status.dart';
import 'package:church_admin/src/features/families/domain/models/person_type.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/father.dart';
import 'package:church_admin/src/features/people/domain/models/hobby.dart';
import 'package:church_admin/src/features/people/domain/models/job.dart';
import 'package:church_admin/src/features/people/domain/models/person_account_and_phone_fields.dart';
import 'package:church_admin/src/features/people/domain/models/person_field_order.dart';
import 'package:church_admin/src/features/people/domain/models/person_links_json.dart';
import 'package:church_admin/src/features/people/domain/models/person_state.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/classes_persons.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/persons_groups.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/persons_hobbies.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/persons_services.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/persons_tags.dart';
import 'package:church_admin/src/features/people/domain/models/school.dart';
import 'package:church_admin/src/features/people/domain/models/shammas_level.dart';
import 'package:church_admin/src/features/people/domain/models/tag.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:church_admin/src/features/places/domain/models/address_detail_fields.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'person.freezed.dart';
part 'person.g.dart';

@freezed
@JsonSerializable()
@Queryable(extensible: true)
class Person extends ViewableWithIDAndImage
    with _$Person
    implements SerializableExtra, HasDataCheck {
  static const Duration maxSpiritDataAge = Duration(days: 60);

  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  final int? nationalId;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField()
  final String name;

  @QueryableField()
  final Address? address;

  @JsonKey(defaultValue: <PhoneContact>[])
  final List<PhoneContact> contacts;

  @JsonKey(defaultValue: <FamilyPhoneContact>[])
  final List<FamilyPhoneContact> familyContacts;

  @LocalDateTimeConverter()
  @QueryableField()
  final DateTime? birthdate;

  @QueryableField.birthday()
  final String? birthday;

  @GenderIsMaleConverter()
  @QueryableField()
  final Gender gender;

  @QueryableField()
  final bool isShammas;

  final String? shammasLevelId;

  @QueryableField()
  final ShammasLevel? shammasLevel;

  @QueryableField()
  final School? school;

  final String? schoolId;

  @QueryableField()
  final College? college;

  final String? collegeId;

  @QueryableField()
  final Church? church;

  final String? churchId;

  @QueryableField()
  final Father? father;

  final String? fatherId;

  @QueryableField()
  final WorkStatus? workStatus;

  @QueryableField()
  final Job? job;

  final String? jobId;

  @QueryableField()
  final String? jobDescription;

  @QueryableField()
  final Qualification? qualification;

  final String? qualificationId;

  @QueryableField()
  final Discipline? discipline;

  final String? disciplineId;

  @QueryableField()
  final MartialStatus? martialStatus;

  @QueryableField()
  final PersonType? personType;

  final String? personTypeId;

  @QueryableField()
  final PersonState? state;

  final String? stateId;

  @QueryableField()
  final bool isServant;

  @QueryableField()
  final Church? servingChurch;

  @QueryableField()
  final String? serviceType;

  @QueryableField()
  final String? notes;

  @QueryableField()
  final Family? family;

  final String? familyId;

  @QueryableField()
  final Store? store;

  final String? storeId;

  @QueryableField()
  final StudyYear? studyYear;

  final int? studyYearId;

  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField()
  final Color? color;

  @LocalDateTimeConverter()
  @QueryableField()
  final DateTime? photoUpdatedAt;

  @override
  final String? blurhash;

  @QueryableField()
  final LastRecordedByInfo? lastConfession;

  @QueryableField()
  final LastRecordedByInfo? lastKodas;

  @QueryableField()
  final LastRecordedByInfo? lastAttendance;

  @QueryableField()
  final LastRecordedByInfo? lastCall;

  @QueryableField()
  final LastRecordedByInfo? lastVisit;

  @QueryableField()
  final LastRecordedByInfo? lastEdit;

  @override
  @QueryableField()
  final DataCheck? dataCheck;

  @JsonKey(fromJson: personsClassesFromJson, toJson: personsClassesToJson)
  @QueryableField.manyToMany(through: ClassesPersons)
  final List<Class>? classes;

  @JsonKey(fromJson: personsGroupsFromJson, toJson: personsGroupsToJson)
  @QueryableField.manyToMany(through: PersonsGroups)
  final List<Group>? groups;

  @JsonKey(fromJson: personsServicesFromJson, toJson: personsServicesToJson)
  @QueryableField.manyToMany(through: PersonsServices)
  final List<Service>? services;

  @JsonKey(fromJson: personsTagsFromJson, toJson: personsTagsToJson)
  @QueryableField.manyToMany(through: PersonsTags)
  final List<Tag>? tags;

  @JsonKey(fromJson: personsHobbiesFromJson, toJson: personsHobbiesToJson)
  @QueryableField.manyToMany(through: PersonsHobbies)
  final List<Hobby>? hobbies;

  @QueryableField()
  final User? user;

  final String? uid;

  @QueryableField.history()
  final List<LastRecordedByInfo>? kodasHistory;

  @QueryableField.history(type: AttendanceRecord)
  final List<LastRecordedByInfo>? attendanceHistory;

  @QueryableField.history()
  final List<LastRecordedByInfo>? confessionHistory;

  @QueryableField.history()
  final List<LastRecordedByInfo>? callHistory;

  @QueryableField.history()
  final List<LastRecordedByInfo>? visitHistory;

  @QueryableField.history()
  final List<LastRecordedByInfo>? editHistory;

  @QueryableField.aggregate(type: AggregateData)
  final HistoryAggregateData? kodasHistoryAggregate;

  @QueryableField.aggregate(type: AggregateData)
  final HistoryAggregateData? attendanceHistoryAggregate;

  @QueryableField.aggregate(type: AggregateData)
  final HistoryAggregateData? confessionHistoryAggregate;

  @QueryableField.aggregate(type: AggregateData)
  final HistoryAggregateData? callHistoryAggregate;

  @QueryableField.aggregate(type: AggregateData)
  final HistoryAggregateData? visitHistoryAggregate;

  @QueryableField.aggregate(type: AggregateData)
  final HistoryAggregateData? editHistoryAggregate;

  @override
  @JsonKey(includeToJson: false)
  final bool userCanEdit;

  @QueryableField()
  Point? get geolocation => address?.geolocation;

  @override
  String get typeName => AdvancedQueriesMetadata().person.name;
  @override
  ObjectImageInfo get imageInfo =>
      ObjectImageInfo('persons', id, lastUpdatedTime: photoUpdatedAt);

  Person({
    required this.id,
    required this.name,
    this.contacts = const [],
    this.familyContacts = const [],
    this.gender = Gender.male,
    this.isShammas = false,
    this.workStatus = WorkStatus.employed,
    this.martialStatus = MartialStatus.single,
    this.isServant = false,
    this.userCanEdit = false,
    this.nationalId,
    this.address,
    this.birthdate,
    this.birthday,
    this.shammasLevelId,
    this.shammasLevel,
    this.school,
    this.schoolId,
    this.college,
    this.collegeId,
    this.church,
    this.churchId,
    this.father,
    this.fatherId,
    this.job,
    this.jobId,
    this.jobDescription,
    this.qualification,
    this.qualificationId,
    this.discipline,
    this.disciplineId,
    this.personType,
    this.personTypeId,
    this.state,
    this.stateId,
    this.servingChurch,
    this.serviceType,
    this.notes,
    this.family,
    this.familyId,
    this.store,
    this.storeId,
    this.studyYear,
    this.studyYearId,
    this.color,
    this.photoUpdatedAt,
    this.blurhash,
    LastRecordedByInfo? lastConfession,
    LastRecordedByInfo? lastKodas,
    LastRecordedByInfo? lastAttendance,
    LastRecordedByInfo? lastCall,
    LastRecordedByInfo? lastVisit,
    LastRecordedByInfo? lastEdit,
    this.dataCheck,
    this.classes,
    this.groups,
    this.services,
    this.tags,
    this.hobbies,
    this.uid,
    this.user,
    this.kodasHistory,
    this.attendanceHistory,
    this.confessionHistory,
    this.callHistory,
    this.visitHistory,
    this.editHistory,
    this.kodasHistoryAggregate,
    this.attendanceHistoryAggregate,
    this.confessionHistoryAggregate,
    this.callHistoryAggregate,
    this.visitHistoryAggregate,
    this.editHistoryAggregate,
  }) : lastConfession =
           lastConfession ??
           confessionHistoryAggregate.latestOr(confessionHistory),
       lastKodas = lastKodas ?? kodasHistoryAggregate.latestOr(kodasHistory),
       lastAttendance =
           lastAttendance ??
           attendanceHistoryAggregate.latestOr(attendanceHistory),
       lastCall = lastCall ?? callHistoryAggregate.latestOr(callHistory),
       lastVisit = lastVisit ?? visitHistoryAggregate.latestOr(visitHistory),
       lastEdit = lastEdit ?? editHistoryAggregate.latestOr(editHistory);

  factory Person.fromJson(Map<String, Object?> json) => _$PersonFromJson(json);

  @override
  Json toJson() => _$PersonToJson(this);
}

// Extends the generated private base, which only this library can see
// ignore: solid_lints/avoid_multiple_declarations_per_file
class PersonFields extends _PersonFields
    with AddressDetailFields, PersonAccountAndPhoneFields {
  @override
  FieldMetadata<Point> get geolocation =>
      address.redirectTo(AddressFields().geolocation, isExpandable: false);

  @override
  List<FieldMetadata<Object>> get allFields => {
    ...inMenuOrder,
    ...super.allFields,
  }.toList();

  @override
  Map<String, FieldMetadata<Object>> get allFieldsByName => {
    for (final field in allFields) field.name: field,
  };

  PersonFields();
}
