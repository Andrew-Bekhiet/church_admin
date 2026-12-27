import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/models/local_date_time_converter.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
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
import 'package:church_admin/src/features/advanced_search/domain/models/phone_search_field_metadata.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_analysis/data/models/aggregate_data.dart';
import 'package:church_admin/src/features/data_analysis/data/models/history_aggregate_data.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/data_checks/domain/models/has_data_check.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/church.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/college.dart';
import 'package:church_admin/src/features/data_entry/domain/models/district.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/father.dart';
import 'package:church_admin/src/features/data_entry/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/gender.dart';
import 'package:church_admin/src/features/data_entry/domain/models/gender_is_male_converter.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/hobby.dart';
import 'package:church_admin/src/features/data_entry/domain/models/job.dart';
import 'package:church_admin/src/features/data_entry/domain/models/martial_status.dart';
import 'package:church_admin/src/features/data_entry/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_state.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:church_admin/src/features/data_entry/domain/models/qualification.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/classes_persons.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/persons_groups.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/persons_hobbies.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/persons_services.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/persons_tags.dart';
import 'package:church_admin/src/features/data_entry/domain/models/school.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/shammas_level.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/tag.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/data_entry/domain/models/work_status.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'person.freezed.dart';
part 'person.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'المخدومين', extensible: true)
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
  @QueryableField(label: 'الاسم')
  final String name;

  @QueryableField(label: 'تفاصيل العنوان')
  final Address? address;

  @JsonKey(defaultValue: <PhoneContact>[])
  final List<PhoneContact> contacts;

  @JsonKey(defaultValue: <FamilyPhoneContact>[])
  final List<FamilyPhoneContact> familyContacts;

  @LocalDateTimeConverter()
  @QueryableField(label: 'تاريخ الميلاد')
  final DateTime? birthdate;

  @QueryableField.birthday(label: 'يوم وشهر الميلاد')
  final String? birthday;

  @GenderIsMaleConverter()
  @QueryableField(label: 'النوع')
  final Gender gender;

  @QueryableField(label: 'شماس؟')
  final bool isShammas;

  final String? shammasLevelId;

  @QueryableField(label: 'رتبة الشموسية')
  final ShammasLevel? shammasLevel;

  @QueryableField(label: 'المدرسة')
  final School? school;

  final String? schoolId;

  @QueryableField(label: 'الكلية')
  final College? college;

  final String? collegeId;

  @QueryableField(label: 'الكنيسة')
  final Church? church;

  final String? churchId;

  @QueryableField(label: 'اب الاعتراف')
  final Father? father;

  final String? fatherId;

  @QueryableField(label: 'حالة العمل')
  final WorkStatus? workStatus;

  @QueryableField(label: 'الوظيفة')
  final Job? job;

  final String? jobId;

  @QueryableField(label: 'تفاصيل الوظيفة')
  final String? jobDescription;

  @QueryableField(label: 'المؤهل')
  final Qualification? qualification;

  final String? qualificationId;

  @QueryableField(label: 'الحالة الاجتماعية')
  final MartialStatus? martialStatus;

  @QueryableField(label: 'نوع الفرد في العائلة')
  final PersonType? personType;

  final String? personTypeId;

  @QueryableField(label: 'الحالة الروحية')
  final PersonState? state;

  final String? stateId;

  @QueryableField(label: 'خادم؟')
  final bool isServant;

  @QueryableField(label: 'الكنيسة التي يخدم بها')
  final Church? servingChurch;

  @QueryableField(label: 'نوع الخدمة')
  final String? serviceType;

  @QueryableField(label: 'ملاحظات')
  final String? notes;

  @QueryableField(label: 'العائلة')
  final Family? family;

  final String? familyId;

  @QueryableField(label: 'المتجر')
  final Store? store;

  final String? storeId;

  @QueryableField(label: 'السنة الدراسية')
  final StudyYear? studyYear;

  final int? studyYearId;

  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField(label: 'اللون')
  final Color? color;

  @LocalDateTimeConverter()
  @QueryableField(label: 'أخر تحديث للصورة')
  final DateTime? photoUpdatedAt;

  @override
  final String? blurhash;

  @QueryableField(label: 'أخر اعتراف')
  final LastRecordedByInfo? lastConfession;

  @QueryableField(label: 'أخر تناول')
  final LastRecordedByInfo? lastKodas;

  @QueryableField(label: 'أخر حضور')
  final LastRecordedByInfo? lastAttendance;

  @QueryableField(label: 'أخر مكالمات')
  final LastRecordedByInfo? lastCall;

  @QueryableField(label: 'أخر افتقاد')
  final LastRecordedByInfo? lastVisit;

  @QueryableField(label: 'أخر تحديث البيانات')
  final LastRecordedByInfo? lastEdit;

  @override
  @QueryableField(label: 'اكتمال البيانات')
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

  @QueryableField(label: 'بيانات الخادم')
  final User? user;

  final String? uid;

  @QueryableField.history(label: 'سجل التناول')
  final List<LastRecordedByInfo>? kodasHistory;

  @QueryableField.history(label: 'سجل الحضور', type: AttendanceRecord)
  final List<LastRecordedByInfo>? attendanceHistory;

  @QueryableField.history(label: 'سجل الاعتراف')
  final List<LastRecordedByInfo>? confessionHistory;

  @QueryableField.history(label: 'سجل المكالمات')
  final List<LastRecordedByInfo>? callHistory;

  @QueryableField.history(label: 'سجل الافتقاد')
  final List<LastRecordedByInfo>? visitHistory;

  @QueryableField.history(label: 'سجل تحديث البيانات')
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

  @QueryableField(label: 'الموقع')
  Point? get geolocation => address?.geolocation;

  @override
  String get typeName => AdvancedQueriesMetadata().person.name;
  @override
  ObjectImageInfo get imageInfo =>
      FunctionsObjectImageInfo('persons', id, lastUpdatedTime: photoUpdatedAt);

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
class PersonFields extends _PersonFields with AddressDetailFields {
  FieldMetadata<String> get uid => FieldMetadata<String>(
    parentType: Person,
    name: 'uid',
    label: 'معرف حساب المستخدم',
    operators: {...StringOperator.values},
    isCodeOnly: true,
    getValue: (obj) => obj is Person ? obj.uid : null,
  );

  FieldMetadata<String> get mainPhone => PhoneSearchFieldMetadata(
    parentType: Person,
    name: 'mainPhone',
    label: 'رقم الهاتف',
  );

  @override
  FieldMetadata<Point> get geolocation =>
      address.redirectTo(AddressFields().geolocation, isExpandable: false);

  @override
  List<FieldMetadata<Object>> get allFields => {
    id,
    name,
    address,
    fullAddressText,
    area,
    street,
    district,
    geolocation,
    mainPhone,
    birthdate,
    birthday,
    gender,
    isServant,
    church,
    father,
    isShammas,
    shammasLevel,
    workStatus,
    studyYear,
    school,
    college,
    qualification,
    job,
    jobDescription,
    martialStatus,
    personType,
    state,
    hobbies,
    notes,
    tags,
    family,
    store,
    classes,
    groups,
    services,
    user,
    confessionHistory,
    lastConfession,
    kodasHistory,
    lastKodas,
    attendanceHistory,
    lastAttendance,
    callHistory,
    lastCall,
    visitHistory,
    lastVisit,
    editHistory,
    lastEdit,
    ...super.allFields,
  }.toList();

  @override
  Map<String, FieldMetadata<Object>> get allFieldsByName => {
    for (final field in allFields) field.name: field,
  };

  PersonFields();
}
