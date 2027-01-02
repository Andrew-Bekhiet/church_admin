// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'advanced_queries_metadata.dart';

// **************************************************************************
// QueryablesRegistryGenerator
// **************************************************************************

abstract final class _$AdvancedQueriesMetadata {
  _$AdvancedQueriesMetadata();

  final attendanceRecord = QueryableType<AttendanceRecord>(
    name: 'AttendanceRecord',
    label: t.attendance.attendanceRecordFields.title,
    fieldsMetadata: AttendanceRecordFields().allFields,
    fieldsMetadataByName: AttendanceRecordFields().allFieldsByName,
    fromJson: AttendanceRecord.fromJson,
    keyField: AttendanceRecordFields().id,
  );

  final aggregateData = QueryableType<AggregateData>(
    name: 'AggregateData',
    label: t.dataAnalysis.aggregateDataFields.title,
    fieldsMetadata: AggregateDataFields().allFields,
    fieldsMetadataByName: AggregateDataFields().allFieldsByName,
    fromJson: AggregateData.fromJson,
  );

  final historyAggregateData = QueryableType<HistoryAggregateData>(
    name: 'HistoryAggregateData',
    label: 'HistoryAggregateData',
    fieldsMetadata: HistoryAggregateDataFields().allFields,
    fieldsMetadataByName: HistoryAggregateDataFields().allFieldsByName,
    fromJson: HistoryAggregateData.fromJson,
  );

  final dataCheck = QueryableType<DataCheck>(
    name: 'DataCheck',
    label: t.dataChecks.dataCheckFields.title,
    fieldsMetadata: DataCheckFields().allFields,
    fieldsMetadataByName: DataCheckFields().allFieldsByName,
    fromJson: DataCheck.fromJson,
    keyField: DataCheckFields().familyId,
  );

  final church = QueryableType<Church>(
    name: 'Church',
    label: t.families.churchFields.title,
    fieldsMetadata: ChurchFields().allFields,
    fieldsMetadataByName: ChurchFields().allFieldsByName,
    fromJson: Church.fromJson,
    keyField: ChurchFields().id,
  );

  final family = QueryableType<Family>(
    name: 'Family',
    label: t.families.familyFields.title,
    fieldsMetadata: FamilyFields().allFields,
    fieldsMetadataByName: FamilyFields().allFieldsByName,
    fromJson: Family.fromJson,
    keyField: FamilyFields().id,
  );

  final martialStatus = QueryableType<MartialStatus>.enum$(
    name: 'MartialStatus',
    label: t.families.martialStatusFields.title,
    byName: MartialStatus.byName,
    enumValues: MartialStatus.values,
  );

  final personType = QueryableType<PersonType>(
    name: 'PersonType',
    label: t.families.personTypeFields.title,
    fieldsMetadata: PersonTypeFields().allFields,
    fieldsMetadataByName: PersonTypeFields().allFieldsByName,
    fromJson: PersonType.fromJson,
    keyField: PersonTypeFields().id,
  );

  final familiesFamilies = QueryableType<FamiliesFamilies>(
    name: 'FamiliesFamilies',
    label: t.families.familiesFamiliesFields.title,
    fieldsMetadata: FamiliesFamiliesFields().allFields,
    fieldsMetadataByName: FamiliesFamiliesFields().allFieldsByName,
    fromJson: FamiliesFamilies.fromJson,
  );

  final lastRecordedByInfo = QueryableType<LastRecordedByInfo>(
    name: 'LastRecordedByInfo',
    label: t.history.lastRecordedByInfoFields.title,
    fieldsMetadata: LastRecordedByInfoFields().allFields,
    fieldsMetadataByName: LastRecordedByInfoFields().allFieldsByName,
    fromJson: LastRecordedByInfo.fromJson,
  );

  final $class = QueryableType<Class>(
    name: 'Class',
    label: t.meetings.classFields.title,
    fieldsMetadata: ClassFields().allFields,
    fieldsMetadataByName: ClassFields().allFieldsByName,
    fromJson: Class.fromJson,
    keyField: ClassFields().id,
  );

  final group = QueryableType<Group>(
    name: 'Group',
    label: t.meetings.groupFields.title,
    fieldsMetadata: GroupFields().allFields,
    fieldsMetadataByName: GroupFields().allFieldsByName,
    fromJson: Group.fromJson,
    keyField: GroupFields().id,
  );

  final meeting = QueryableType<Meeting>(
    name: 'Meeting',
    label: t.meetings.meetingFields.title,
    fieldsMetadata: MeetingFields().allFields,
    fieldsMetadataByName: MeetingFields().allFieldsByName,
    fromJson: Meeting.fromJson,
    keyField: MeetingFields().id,
  );

  final service = QueryableType<Service>(
    name: 'Service',
    label: t.meetings.serviceFields.title,
    fieldsMetadata: ServiceFields().allFields,
    fieldsMetadataByName: ServiceFields().allFieldsByName,
    fromJson: Service.fromJson,
    keyField: ServiceFields().id,
  );

  final studyYear = QueryableType<StudyYear>(
    name: 'StudyYear',
    label: t.meetings.studyYearFields.title,
    fieldsMetadata: StudyYearFields().allFields,
    fieldsMetadataByName: StudyYearFields().allFieldsByName,
    fromJson: StudyYear.fromJson,
    keyField: StudyYearFields().order,
  );

  final college = QueryableType<College>(
    name: 'College',
    label: t.people.collegeFields.title,
    fieldsMetadata: CollegeFields().allFields,
    fieldsMetadataByName: CollegeFields().allFieldsByName,
    fromJson: College.fromJson,
    keyField: CollegeFields().id,
  );

  final discipline = QueryableType<Discipline>(
    name: 'Discipline',
    label: t.people.disciplineFields.title,
    fieldsMetadata: DisciplineFields().allFields,
    fieldsMetadataByName: DisciplineFields().allFieldsByName,
    fromJson: Discipline.fromJson,
    keyField: DisciplineFields().id,
  );

  final father = QueryableType<Father>(
    name: 'Father',
    label: t.people.fatherFields.title,
    fieldsMetadata: FatherFields().allFields,
    fieldsMetadataByName: FatherFields().allFieldsByName,
    fromJson: Father.fromJson,
    keyField: FatherFields().id,
  );

  final hobby = QueryableType<Hobby>(
    name: 'Hobby',
    label: t.people.hobbyFields.title,
    fieldsMetadata: HobbyFields().allFields,
    fieldsMetadataByName: HobbyFields().allFieldsByName,
    fromJson: Hobby.fromJson,
    keyField: HobbyFields().id,
  );

  final job = QueryableType<Job>(
    name: 'Job',
    label: t.people.jobFields.title,
    fieldsMetadata: JobFields().allFields,
    fieldsMetadataByName: JobFields().allFieldsByName,
    fromJson: Job.fromJson,
    keyField: JobFields().id,
  );

  final person = QueryableType<Person>(
    name: 'Person',
    label: t.people.personFields.title,
    fieldsMetadata: PersonFields().allFields,
    fieldsMetadataByName: PersonFields().allFieldsByName,
    fromJson: Person.fromJson,
    keyField: PersonFields().id,
  );

  final personState = QueryableType<PersonState>(
    name: 'PersonState',
    label: t.people.personStateFields.title,
    fieldsMetadata: PersonStateFields().allFields,
    fieldsMetadataByName: PersonStateFields().allFieldsByName,
    fromJson: PersonState.fromJson,
    keyField: PersonStateFields().id,
  );

  final qualification = QueryableType<Qualification>(
    name: 'Qualification',
    label: t.people.qualificationFields.title,
    fieldsMetadata: QualificationFields().allFields,
    fieldsMetadataByName: QualificationFields().allFieldsByName,
    fromJson: Qualification.fromJson,
    keyField: QualificationFields().id,
  );

  final classesPersons = QueryableType<ClassesPersons>(
    name: 'ClassesPersons',
    label: t.people.classesPersonsFields.title,
    fieldsMetadata: ClassesPersonsFields().allFields,
    fieldsMetadataByName: ClassesPersonsFields().allFieldsByName,
    fromJson: ClassesPersons.fromJson,
  );

  final personsGroups = QueryableType<PersonsGroups>(
    name: 'PersonsGroups',
    label: t.people.personsGroupsFields.title,
    fieldsMetadata: PersonsGroupsFields().allFields,
    fieldsMetadataByName: PersonsGroupsFields().allFieldsByName,
    fromJson: PersonsGroups.fromJson,
  );

  final personsHobbies = QueryableType<PersonsHobbies>(
    name: 'PersonsHobbies',
    label: t.people.personsHobbiesFields.title,
    fieldsMetadata: PersonsHobbiesFields().allFields,
    fieldsMetadataByName: PersonsHobbiesFields().allFieldsByName,
    fromJson: PersonsHobbies.fromJson,
  );

  final personsServices = QueryableType<PersonsServices>(
    name: 'PersonsServices',
    label: t.people.personsServicesFields.title,
    fieldsMetadata: PersonsServicesFields().allFields,
    fieldsMetadataByName: PersonsServicesFields().allFieldsByName,
    fromJson: PersonsServices.fromJson,
  );

  final personsTags = QueryableType<PersonsTags>(
    name: 'PersonsTags',
    label: t.people.personsTagsFields.title,
    fieldsMetadata: PersonsTagsFields().allFields,
    fieldsMetadataByName: PersonsTagsFields().allFieldsByName,
    fromJson: PersonsTags.fromJson,
  );

  final school = QueryableType<School>(
    name: 'School',
    label: t.people.schoolFields.title,
    fieldsMetadata: SchoolFields().allFields,
    fieldsMetadataByName: SchoolFields().allFieldsByName,
    fromJson: School.fromJson,
    keyField: SchoolFields().id,
  );

  final shammasLevel = QueryableType<ShammasLevel>(
    name: 'ShammasLevel',
    label: t.people.shammasLevelFields.title,
    fieldsMetadata: ShammasLevelFields().allFields,
    fieldsMetadataByName: ShammasLevelFields().allFieldsByName,
    fromJson: ShammasLevel.fromJson,
    keyField: ShammasLevelFields().id,
  );

  final tag = QueryableType<Tag>(
    name: 'Tag',
    label: t.people.tagFields.title,
    fieldsMetadata: TagFields().allFields,
    fieldsMetadataByName: TagFields().allFieldsByName,
    fromJson: Tag.fromJson,
    keyField: TagFields().id,
  );

  final workStatus = QueryableType<WorkStatus>.enum$(
    name: 'WorkStatus',
    label: t.people.workStatusFields.title,
    byName: WorkStatus.byName,
    enumValues: WorkStatus.values,
  );

  final address = QueryableType<Address>(
    name: 'Address',
    label: t.places.addressFields.title,
    fieldsMetadata: AddressFields().allFields,
    fieldsMetadataByName: AddressFields().allFieldsByName,
    fromJson: Address.fromJson,
    keyField: AddressFields().id,
  );

  final area = QueryableType<Area>(
    name: 'Area',
    label: t.places.areaFields.title,
    fieldsMetadata: AreaFields().allFields,
    fieldsMetadataByName: AreaFields().allFieldsByName,
    fromJson: Area.fromJson,
    keyField: AreaFields().id,
  );

  final district = QueryableType<District>(
    name: 'District',
    label: t.places.districtFields.title,
    fieldsMetadata: DistrictFields().allFields,
    fieldsMetadataByName: DistrictFields().allFieldsByName,
    fromJson: District.fromJson,
    keyField: DistrictFields().id,
  );

  final areasStreets = QueryableType<AreasStreets>(
    name: 'AreasStreets',
    label: t.places.areasStreetsFields.title,
    fieldsMetadata: AreasStreetsFields().allFields,
    fieldsMetadataByName: AreasStreetsFields().allFieldsByName,
    fromJson: AreasStreets.fromJson,
  );

  final store = QueryableType<Store>(
    name: 'Store',
    label: t.places.storeFields.title,
    fieldsMetadata: StoreFields().allFields,
    fieldsMetadataByName: StoreFields().allFieldsByName,
    fromJson: Store.fromJson,
    keyField: StoreFields().id,
  );

  final street = QueryableType<Street>(
    name: 'Street',
    label: t.places.streetFields.title,
    fieldsMetadata: StreetFields().allFields,
    fieldsMetadataByName: StreetFields().allFieldsByName,
    fromJson: Street.fromJson,
    keyField: StreetFields().id,
  );

  final adminOnData = QueryableType<AdminOnData>(
    name: 'AdminOnData',
    label: t.userManagement.adminOnDataFields.title,
    fieldsMetadata: AdminOnDataFields().allFields,
    fieldsMetadataByName: AdminOnDataFields().allFieldsByName,
    fromJson: AdminOnData.fromJson,
  );

  final usersPermissionsRel = QueryableType<UsersPermissionsRel>(
    name: 'UsersPermissionsRel',
    label: t.userManagement.usersPermissionsRelFields.title,
    fieldsMetadata: UsersPermissionsRelFields().allFields,
    fieldsMetadataByName: UsersPermissionsRelFields().allFieldsByName,
    fromJson: UsersPermissionsRel.fromJson,
  );

  final user = QueryableType<User>(
    name: 'User',
    label: t.userManagement.userFields.title,
    fieldsMetadata: UserFields().allFields,
    fieldsMetadataByName: UserFields().allFieldsByName,
    fromJson: User.fromJson,
    keyField: UserFields().uid,
  );

  final userPermission = QueryableType<UserPermission>.enum$(
    name: 'UserPermission',
    label: t.userManagement.userPermissionFields.title,
    byName: UserPermission.byName,
    enumValues: UserPermission.values,
  );

  late final allQueryables = <QueryableType<Object>>[
    attendanceRecord,
    aggregateData,
    historyAggregateData,
    dataCheck,
    church,
    family,
    martialStatus,
    personType,
    familiesFamilies,
    lastRecordedByInfo,
    $class,
    group,
    meeting,
    service,
    studyYear,
    college,
    discipline,
    father,
    hobby,
    job,
    person,
    personState,
    qualification,
    classesPersons,
    personsGroups,
    personsHobbies,
    personsServices,
    personsTags,
    school,
    shammasLevel,
    tag,
    workStatus,
    address,
    area,
    district,
    areasStreets,
    store,
    street,
    adminOnData,
    usersPermissionsRel,
    user,
    userPermission,
  ];

  late final allQueryablesByType = <Type, QueryableType<Object>>{
    AttendanceRecord: attendanceRecord,
    AggregateData: aggregateData,
    HistoryAggregateData: historyAggregateData,
    DataCheck: dataCheck,
    Church: church,
    Family: family,
    MartialStatus: martialStatus,
    PersonType: personType,
    FamiliesFamilies: familiesFamilies,
    LastRecordedByInfo: lastRecordedByInfo,
    Class: $class,
    Group: group,
    Meeting: meeting,
    Service: service,
    StudyYear: studyYear,
    College: college,
    Discipline: discipline,
    Father: father,
    Hobby: hobby,
    Job: job,
    Person: person,
    PersonState: personState,
    Qualification: qualification,
    ClassesPersons: classesPersons,
    PersonsGroups: personsGroups,
    PersonsHobbies: personsHobbies,
    PersonsServices: personsServices,
    PersonsTags: personsTags,
    School: school,
    ShammasLevel: shammasLevel,
    Tag: tag,
    WorkStatus: workStatus,
    Address: address,
    Area: area,
    District: district,
    AreasStreets: areasStreets,
    Store: store,
    Street: street,
    AdminOnData: adminOnData,
    UsersPermissionsRel: usersPermissionsRel,
    User: user,
    UserPermission: userPermission,
  };
}
